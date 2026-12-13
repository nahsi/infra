{ flake, ... }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.home-assistant-streamdeck-yaml;
  udevRules = "udev/rules.d/60-streamdeck.rules";
in
{
  options.services.home-assistant-streamdeck-yaml = {
    enable = lib.mkEnableOption "Home Assistant on Stream Deck";
    package = lib.mkOption {
      type = lib.types.package;
      default = flake.packages.${pkgs.stdenv.hostPlatform.system}.home-assistant-streamdeck-yaml;
    };
    host = lib.mkOption {
      type = lib.types.str;
      example = "10.2.30.51:8123";
    };
    protocol = lib.mkOption {
      type = lib.types.enum [
        "ws"
        "wss"
      ];
      default = "wss";
    };
    environmentFile = lib.mkOption {
      type = lib.types.path;
      description = "File with `HASS_TOKEN=<long-lived access token>`.";
    };
    configFile = lib.mkOption {
      type = lib.types.path;
      description = "The deck's configuration.yaml.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.etc.${udevRules}.text = ''
      SUBSYSTEM=="usb", ATTRS{idVendor}=="0fd9", GROUP="plugdev", MODE="0660"
      KERNEL=="hidraw*", ATTRS{idVendor}=="0fd9", GROUP="plugdev", MODE="0660"
    '';

    systemd.services = {
      streamdeck-udev = {
        description = "Apply Stream Deck udev rules";
        restartTriggers = [ config.environment.etc.${udevRules}.source ];
        wantedBy = [ "system-manager.target" ];
        before = [ "home-assistant-streamdeck-yaml.service" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          /usr/bin/udevadm control --reload
          /usr/bin/udevadm trigger --attr-match=idVendor=0fd9
        '';
      };

      home-assistant-streamdeck-yaml = {
        description = "Home Assistant on Stream Deck";
        wantedBy = [ "system-manager.target" ];
        wants = [ "network-online.target" ];
        after = [
          "network-online.target"
          "streamdeck-udev.service"
        ];
        # No in-process retries: a lost connection ends the process and systemd starts a fresh one
        environment = {
          HASS_HOST = cfg.host;
          WEBSOCKET_PROTOCOL = cfg.protocol;
          STREAMDECK_CONFIG = cfg.configFile;
          STREAMDECK_ASSETS = "%S/home-assistant-streamdeck-yaml";
        };
        serviceConfig = {
          ExecStartPre = "${pkgs.coreutils}/bin/cp -rn --no-preserve=mode ${cfg.package}/share/home-assistant-streamdeck-yaml/assets/. %S/home-assistant-streamdeck-yaml/";
          ExecStart = lib.getExe cfg.package;
          EnvironmentFile = cfg.environmentFile;
          DynamicUser = true;
          SupplementaryGroups = [ "plugdev" ];
          StateDirectory = "home-assistant-streamdeck-yaml";
          Restart = "always";
          RestartSec = 5;
        };
      };
    };
  };
}

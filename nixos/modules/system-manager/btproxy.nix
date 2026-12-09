{ flake, ... }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.btproxy;
in
{
  options.services.btproxy = {
    enable = lib.mkEnableOption "btproxy, an ESPHome-compatible Bluetooth proxy";
    package = lib.mkOption {
      type = lib.types.package;
      default = flake.packages.${pkgs.stdenv.hostPlatform.system}.btproxy;
    };
    adapter = lib.mkOption {
      type = lib.types.str;
      default = "hci0";
    };
    avoidWifi = lib.mkOption {
      type = lib.types.listOf lib.types.int;
      default = [ ];
      description = "2.4 GHz Wi-Fi channels whose BLE channels connections should avoid.";
    };
    encryptionKeyFile = lib.mkOption {
      type = lib.types.path;
      description = "File with the base64 API encryption key.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.btproxy = {
      description = "btproxy, ESPHome-compatible Bluetooth proxy";
      wantedBy = [ "system-manager.target" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      serviceConfig = {
        ExecStart = lib.escapeShellArgs (
          [
            (lib.getExe cfg.package)
            "-name"
            "btproxy-%H"
            "-backend"
            "kernel"
            "-adapter"
            cfg.adapter
            "-bond-dir"
            "/var/lib/btproxy"
            "-encryption-key-file"
            "%d/key"
          ]
          ++ lib.optionals (cfg.avoidWifi != [ ]) [
            "-avoid-wifi"
            (lib.concatMapStringsSep "," toString cfg.avoidWifi)
          ]
        );
        LoadCredential = "key:${cfg.encryptionKeyFile}";
        Restart = "always";
        RestartSec = 5;
        StateDirectory = "btproxy";
        StateDirectoryMode = "0700";
        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        PrivateTmp = true;
        ProtectKernelTunables = true;
        ProtectKernelModules = true;
        ProtectKernelLogs = true;
        ProtectControlGroups = true;
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        SystemCallArchitectures = "native";
        RestrictAddressFamilies = [
          "AF_UNIX"
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_BLUETOOTH"
        ];
      };
    };
  };
}

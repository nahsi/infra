# 10.2.30.56
{ flake, config, ... }:
{
  imports = builtins.attrValues flake.modules.common ++ [
    flake.modules.system-manager.base
    flake.modules.system-manager.home-assistant-streamdeck-yaml
    flake.modules.system-manager.btproxy
  ];

  nixpkgs.hostPlatform = "aarch64-linux";

  sops = {
    defaultSopsFile = ./secrets.yaml;
    secrets.home-assistant-streamdeck-yaml.restartUnits = [ "home-assistant-streamdeck-yaml.service" ];
    secrets.btproxy.restartUnits = [ "btproxy.service" ];
  };

  services.home-assistant-streamdeck-yaml = {
    enable = true;
    host = "10.2.30.51:8123";
    protocol = "ws";
    environmentFile = config.sops.secrets.home-assistant-streamdeck-yaml.path;
    configFile = ./streamdeck.yaml;
  };

  # The AP6359S Bluetooth sits on the UART (hci_uart_bcm). btsdio also binds the
  # chip's SDIO function and registers a dead adapter that races the UART one for
  # hci0/hci1 at boot; blacklisting it keeps the working adapter at hci0.
  environment.etc."modprobe.d/btsdio-blacklist.conf".text = ''
    blacklist btsdio
  '';

  services.btproxy = {
    enable = true;
    avoidWifi = [ 1 ];
    encryptionKeyFile = config.sops.secrets.btproxy.path;
  };
}

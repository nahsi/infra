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

  services.btproxy = {
    enable = true;
    adapter = "hci1";
    avoidWifi = [ 1 ];
    encryptionKeyFile = config.sops.secrets.btproxy.path;
  };
}

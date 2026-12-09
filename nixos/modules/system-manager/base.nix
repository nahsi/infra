{ config, ... }:
{
  nix.enable = true;

  services.openssh.openFirewall = false;

  users.users.nahsi = {
    group = "nahsi";
    extraGroups = [ "sudo" ];
  };
  users.groups.nahsi.gid = 1000;

  security.sudo = {
    enable = true;
    extraRules = [
      {
        groups = [ "sudo" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

  systemd = {
    services = {
      ssh-system-manager.restartTriggers = [ config.environment.etc."ssh/sshd_config".source ];
      nix-gc = {
        description = "Nix garbage collector";
        serviceConfig.Type = "oneshot";
        script = "${config.nix.package}/bin/nix-collect-garbage --delete-older-than 14d";
        startAt = "weekly";
      };
    };
    timers.nix-gc.timerConfig.Persistent = true;
  };
}

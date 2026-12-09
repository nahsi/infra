{ hostName, ... }:
{
  networking.hostName = hostName;

  users.users.nahsi.extraGroups = [ "wheel" ];
  security.sudo.wheelNeedsPassword = false;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
}

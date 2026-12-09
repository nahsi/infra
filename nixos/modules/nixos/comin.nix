{ inputs, ... }:
{ config, ... }:
{
  imports = [ inputs.comin.nixosModules.comin ];

  services.comin = {
    enable = true;
    hostname = config.networking.hostName;
    repositorySubdir = "nixos";
    remotes = [
      {
        name = "origin";
        url = "https://github.com/nahsi/infra.git";
        branches.main.name = "main";
      }
    ];
  };
}

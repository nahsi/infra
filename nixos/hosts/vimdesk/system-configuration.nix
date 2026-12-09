# 10.2.30.56
{ flake, ... }:
{
  imports = builtins.attrValues flake.modules.common ++ [ flake.modules.system-manager.base ];

  nixpkgs.hostPlatform = "aarch64-linux";
}

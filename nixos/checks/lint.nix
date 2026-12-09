{ inputs, pkgs, ... }:
let
  inherit (pkgs.stdenv.hostPlatform) system;
in
inputs.git-hooks.lib.${system}.run {
  src = inputs.self;
  hooks = {
    treefmt = {
      enable = true;
      package = inputs.self.formatter.${system};
    };
    statix.enable = true;
    deadnix.enable = true;
  };
}

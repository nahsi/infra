{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ "nahsi" ];
    auto-optimise-store = true;
    min-free = 1024 * 1024 * 1024;
    max-free = 4 * 1024 * 1024 * 1024;
  };
}

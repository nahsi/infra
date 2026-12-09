{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    curl
    git
    htop
    jq
    vim
  ];
}

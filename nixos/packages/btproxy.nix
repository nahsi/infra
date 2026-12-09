{ pkgs, ... }:
pkgs.buildGoModule rec {
  pname = "btproxy";
  version = "0.10.0";

  src = pkgs.fetchFromGitHub {
    owner = "yuzi-co";
    repo = "btproxy";
    tag = "v${version}";
    hash = "sha256-raqQIOC1JzOiYqhJB6MRYm42DTUZ5CofUIn0sJSO9CM=";
  };

  vendorHash = "sha256-0CvWnhT4uH5x2Ka7bxQIVWcT6lLNlPNdKqMSA4EPbkY=";
  subPackages = [ "cmd/btproxy" ];
  env.CGO_ENABLED = 0;
  ldflags = [
    "-s"
    "-w"
  ];
  doCheck = false;

  meta.mainProgram = pname;
}

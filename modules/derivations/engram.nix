pkgs:
pkgs.buildGoModule rec {
  pname = "engram";
  version = "3.7.2";
  subPackages = [ "engram" ];
  src = pkgs.fetchFromGitHub {
    owner = "Gentleman-Programming";
    repo = "engram";
    rev = "v${version}";
    sha256 = "c6ba9e3c0e98ffa0d5591481d8670a575e7b70b0";
  };
}

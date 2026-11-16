{
  description = "Nix modules with my Opencode configuration";

  inputs = {
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { ... }: {
    homeModules.caddy = import ./modules/opencode-home.nix;
  };
}

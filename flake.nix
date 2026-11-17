{
  description = "Nix modules for my agentic development environment";

  inputs = {
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs = { ... }: {
    homeModules.agentic = import ./modules/agentic-home.nix;
  };
}

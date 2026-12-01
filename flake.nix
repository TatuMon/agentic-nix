{
  description = "Nix modules for my agentic development environment";

  inputs = {
    engram-nix.url = "github:TatuMon/engram-nix/fe05f8fd7810875cc7b547cbc791f6f4230f5a65";
    gga-nix.url = "github:TatuMon/gga-nix/eb5828450872154239d839dad6838ef5f374d103";
    codegraph-nix.url = "github:TatuMon/codegraph-nix/2ba6931c9d37369b4c518758a513a737487c5925";
  };

  outputs =
    {
      engram-nix,
      gga-nix,
      codegraph-nix,
      ...
    }:
    {
      homeModules.agentic = import ./modules/agentic-home.nix engram-nix gga-nix codegraph-nix;
    };
}

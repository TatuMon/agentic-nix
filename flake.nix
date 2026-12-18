{
  description = "Nix modules for my agentic development environment";

  inputs = {
    engram-nix.url = "github:TatuMon/engram-nix/fe05f8fd7810875cc7b547cbc791f6f4230f5a65";
    gga-nix.url = "github:TatuMon/gga-nix/eb5828450872154239d839dad6838ef5f374d103";
    codegraph-nix.url = "github:TatuMon/codegraph-nix/v0.0.1";
  };

  outputs =
    {
      engram-nix,
      gga-nix,
      codegraph-nix,
      ...
    }:
    {
      homeModules.agentic = import ./modules/agentic-home engram-nix gga-nix codegraph-nix;
    };
}

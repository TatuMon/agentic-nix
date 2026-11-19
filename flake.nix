{
  description = "Nix modules for my agentic development environment";

  inputs = {
    engram-nix.url = "github:TatuMon/engram-nix/fe05f8fd7810875cc7b547cbc791f6f4230f5a65";
  };

  outputs = { engram-nix, ... }: {
    homeModules.agentic = import ./modules/agentic-home.nix engram-nix;
  };
}

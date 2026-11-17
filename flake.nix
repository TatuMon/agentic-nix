{
  description = "Nix modules for my agentic development environment";

  outputs = { ... }: {
    homeModules.agentic = import ./modules/agentic-home.nix;
  };
}

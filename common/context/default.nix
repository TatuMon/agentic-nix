# Returns content for AGENTS.md based on agentic configuration
{ lib, agenticConfig }:
let
  mainContext = builtins.readFile ./context.md;
  codegraphContext = builtins.readFile ./codegraph-context.md;
in
lib.concatStringsSep "\n" (
  [ mainContext ] ++ (lib.optionals agenticConfig.codegraph.enable [ codegraphContext ])
)

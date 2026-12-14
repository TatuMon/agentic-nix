# Function that returns a module
engramFlake: ggaFlake: codegraphFlake:
{
  lib,
  pkgs,
  config,
  ...
}:
let
  inherit (lib) types;

  engramPkg = engramFlake.packages.${pkgs.stdenv.hostPlatform.system}.default;
  ggaPkg = ggaFlake.packages.${pkgs.stdenv.hostPlatform.system}.default;
  codegraphPkg = codegraphFlake.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [
    ./permissions.nix
    ./skills.nix
    ./agents.nix
  ];

  options.agentic = {
    enable = lib.mkEnableOption "Tatumon's agentic environment";

    engram = {
      enable = lib.mkOption {
        type = types.bool;
        default = true;
        description = "Whether to enable engram";
      };

      package = lib.mkOption {
        type = types.package;
        default = engramPkg;
      };
    };

    gga = {
      enable = lib.mkOption {
        type = types.bool;
        default = true;
        description = "Whether to enable gentleman-guardian-angel";
      };

      package = lib.mkOption {
        type = types.package;
        default = ggaPkg;
      };
    };

    codegraph = {
      enable = lib.mkOption {
        type = types.bool;
        default = true;
        description = "Whether to enable codegraph";
      };

      package = lib.mkOption {
        type = types.package;
        default = codegraphPkg;
      };
    };

    mcp = {
      engram = {
        enable = lib.mkOption {
          type = types.bool;
          default = config.agentic.engram.enable;
          description = "Whether to enable Engram's local MCP server";
        };
      };
      codegraph = {
        enable = lib.mkOption {
          type = types.bool;
          default = config.agentic.codegraph.enable;
          description = "Whether to enable CodeGraph's local MCP server";
        };
      };
      context7 = {
        enable = lib.mkOption {
          type = types.bool;
          default = true;
          description = "Whether to enable Context7's remote MCP server";
        };
      };
      atlassian = {
        enable = lib.mkOption {
          type = types.bool;
          default = true;
          description = "Whether to enable Atlassian's remote MCP server";
        };
      };
    };
  };

  config = lib.mkIf config.agentic.enable {
    programs.mcp = lib.optionalAttrs config.agentic.mcp.context7.enable {
      enable = true;
      servers = {
        context7 = lib.mkDefault {
          type = "remote";
          url = "https://mcp.context7.com/mcp";
        };
      }
      // lib.optionalAttrs config.agentic.mcp.atlassian.enable {
        atlassian = lib.mkDefault {
          type = "remote";
          url = "https://mcp.atlassian.com/v2/mcp";
        };
      }
      // lib.optionalAttrs config.agentic.mcp.engram.enable {
        engram = lib.mkDefault {
          type = "local";
          command = "${engramPkg}/bin/engram";
          args = [
            "mcp"
            "--tools=agent"
          ];
        };
      }
      // lib.optionalAttrs config.agentic.mcp.codegraph.enable {
        codegraph = lib.mkDefault {
          type = "local";
          command = "${codegraphPkg}/bin/codegraph";
          args = [
            "serve"
            "--mcp"
          ];
        };
      };
    };

    programs.opencode = lib.mkDefault {
      enable = true;
      context = import ../../common/context {
        lib = lib;
        agenticConfig = config.agentic;
      };
      # Integrate the MCP servers config from programs.mcp.servers
      enableMcpIntegration = true;
      cli = {
        plugins = [
          "opencode-subagent-statusline"
        ];
        keybinds = {
          "input.newline" = "shift+enter,ctrl+enter,alt+enter,ctrl+j";
        };
        diffs = {
          wrap = "word";
        };
        session = {
          sidebar = "hide";
          scrollbar = false;
          thinking = "hide";
        };
        animations = true;
      };
    };

    home.packages =
      [ ]
      ++ (lib.optionals config.agentic.engram.enable [
        config.agentic.engram.package
      ])
      ++ (lib.optionals config.agentic.gga.enable [
        config.agentic.gga.package
      ])
      ++ (lib.optionals config.agentic.codegraph.enable [
        config.agentic.codegraph.package
      ]);
  };
}

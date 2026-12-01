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

  opencodePermissions = [
    {
      action = "shell";
      resource = "*";
      effect = "allow";
    }
    {
      action = "shell";
      resource = "git commit *";
      effect = "ask";
    }
    {
      action = "shell";
      resource = "git push";
      effect = "ask";
    }
    {
      action = "shell";
      resource = "git push *";
      effect = "ask";
    }
    {
      action = "shell";
      resource = "git push --force *";
      effect = "ask";
    }
    {
      action = "shell";
      resource = "git rebase *";
      effect = "ask";
    }
    {
      action = "shell";
      resource = "git reset --hard *";
      effect = "ask";
    }
    {
      action = "read";
      resource = "*";
      effect = "allow";
    }
    {
      action = "read";
      resource = "**/.env";
      effect = "ask";
    }
    {
      action = "read";
      resource = "**/.env.*";
      effect = "ask";
    }
    {
      action = "read";
      resource = "**/credentials.json";
      effect = "deny";
    }
    {
      action = "read";
      resource = "**/secrets/**";
      effect = "ask";
    }
    {
      action = "read";
      resource = "*.env";
      effect = "ask";
    }
    {
      action = "read";
      resource = "*.env.*";
      effect = "ask";
    }
  ];
in
{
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
      github = {
        enable = lib.mkOption {
          type = types.bool;
          default = true;
          description = "Whether to enable GitHub's remote MCP server";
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
    programs.mcp = {
      enable = true;
      servers = {
        context7 = {
          type = "remote";
          url = "https://mcp.context7.com/mcp";
        };
      }
      // lib.optionalAttrs config.agentic.mcp.github.enable {
        github = {
          type = "http";
          url = "https://api.githubcopilot.com/mcp/";
        };
      }
      // lib.optionalAttrs config.agentic.mcp.atlassian.enable {
        atlassian = {
          type = "remote";
          url = "https://mcp.atlassian.com/v2/mcp";
        };
      }
      // lib.optionalAttrs config.agentic.engram.enable {
        engram = {
          type = "local";
          command = "${engramPkg}/bin/engram";
          args = [
            "mcp"
            "--tools=agent"
          ];
        };
      }
      // lib.optionalAttrs config.agentic.codegraph.enable {
        codegraph = {
          type = "local";
          command = "${codegraphPkg}/bin/codegraph";
          args = [
            "serve"
            "--mcp"
          ];
        };
      };
    };

    programs.opencode = {
      enable = true;
      context = ./context.md;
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
      settings.permissions = opencodePermissions;
    };

    home.packages =
      [ ]
      ++ (lib.optionals config.agentic.engram.enable [
        config.agentic.engram.package
      ])
      ++ (lib.optionals config.agentic.gga.enable [
        config.agentic.gga.package
      ]);
  };
}

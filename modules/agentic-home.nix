# Function that returns a module
engramFlake:
{
  lib,
  pkgs,
  config,
  ...
}:
let
  inherit (lib) types;

  agenticConf = config.agentic;
  engramPkg = engramFlake.packages.${pkgs.stdenv.hostPlatform.system}.default;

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

  config = lib.mkIf agenticConf.enable {
    programs.mcp = {
      enable = true;
      servers = {
        context7 = {
          type = "remote";
          url = "https://mcp.context7.com/mcp";
        };
      }
      // lib.optionalAttrs agenticConf.mcp.github.enable {
        github = {
          type = "http";
          url = "https://api.githubcopilot.com/mcp/";
        };
      }
      // lib.optionalAttrs agenticConf.mcp.atlassian.enable {
        atlassian = {
          type = "remote";
          url = "https://mcp.atlassian.com/v2/mcp";
        };
      }
      // lib.optionalAttrs agenticConf.engram.enable {
        engram = {
          command = lib.concatStringsSep " " [
            "${engramPkg}/bin/engram"
            "mcp"
            "--tools=agent"
          ];
          type = "local";
        };
      };
    };

    programs.opencode = {
      enable = true;
      mutableSettings = true;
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

    home.packages = lib.mkIf agenticConf.engram.enable [
      config.agentic.engram.package
    ];
  };
}

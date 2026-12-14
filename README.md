# agentic-nix

> [!WARNING]
> This is my personal agentic development environment, not intended for public use, so read the
> configuration thoroughly before using it.

## Contents
- [Install](#install)
- [Usage](#usage)
  - [Usual workflow](#usual-workflow)
  - [Glossary](#glossary)
  - [Worktrees management](#worktrees-management)
- [What does this configuration contain](#what-does-this-configuration-contain)
  - [Installed binaries](#installed-binaries)
    - [Extra software](#extra-software)
  - [MCP servers](#mcp-servers)
    - [Locally installed](#locally-installed)
    - [Remote](#remote)
  - [Agents](#agents)
  - [Commands](#commands)
  - [Skills](#skills)

## Install
> Only installable via [nix's home-manager](https://nix-community.github.io/home-manager/)

First write...
```nix
# ~/.config/home-manager/flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agentic-nix = {
      url = "github:TatuMon/agentic-nix/v0.1.0";
    };
    # Your other inputs...
  };

  outputs =
    inputs:
    with inputs;
    let
      pkgs = import nixpkgs {
        config.allowUnfree = true;
      };
    in
    {
      homeConfigurations.tatumon = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgs;
        modules = [
          ./home.nix
          agentic-nix.homeModules.agentic # Include the agentic-nix module in your config
          {
            agentic.enable = true; # Then configure the agentic environment.
          }
          # Your other modules...
        ];
      };
    };
}
```

Then run...
```bash
home-manager switch --flake ~/.config/home-manager/flake.nix
```

## Usage
#### Usual workflow
When working in a new task, we should start with the [`Architect`](#agents) agent, which, similar to
the default Plan agent, helps us to investigate the state of the project and build an implementation
plan. This agent is different because it leverages engram and it's related skill to persist the plan
and it's discoveries in engram's database.

Once we have defined a clear plan thanks to Architect, we can move to the [`Builder`](#agents) agent,
which thoroughly reads it and starts working on the implementation, following clean coding practices.

> Although it's preferable to have Builder work from a plan, we can also ask it to jump straight
into coding, skipping Architect.

After that, when the implementation is finished, we can use [`Scribe`](#agents) to ask it to write the
documentation of the changes that were introduced.

Finally, when we want to push our changes to our remote git repo, we can use the [`/git-pr`](#commands) command
to commit them in an appropiate branch and create the PR.

#### Glossary
Thanks to the [`project-glossary`](#skills) skill, we can maintain a collection of terms related to
the current project, so we prevent the agent from re-defining or forgetting them. These definitions
are persisted in engram, if enabled, or `project-root/docs/glossary/` if it isn't.

#### Worktrees management
By default, none of the agents use worktrees. However, I tend to use them when working on multiple
issues that are complex enough to require a considerable amount of time or involve modifying multiple
conflicting files. For this, you have a set tools to manage them:
- Before starting, you can ask `Builder` to create a dedicated worktree to work on.
- When using `/git-pr` on a worktree, the PR will be based on it.
- You can use [`/worktree-cleanup`](#commands) to clean unused worktrees and detect those with pending work.


## What does this configuration contain

### Installed binaries
- [**Opencode 2**](https://opencode.ai): configured using it's [home-manager options](https://mynixos.com/home-manager/options/programs.opencode)

#### Extra software
|                                   Name                                   |                           Flake                           |         Enabled by         | Default |
|:------------------------------------------------------------------------:|:---------------------------------------------------------:|:--------------------------:|:-------:|
| [Engram](https://github.com/Gentleman-Programming/engram)                | [engram-nix](https://github.com/TatuMon/engram-nix)       | `agentic.engram.enable`    | true    |
| [GGA](https://github.com/Gentleman-Programming/gentleman-guardian-angel) | [gga-nix](https://github.com/TatuMon/gga-nix)             | `agentic.gga.enable`       | true    |
| [CodeGraph](https://github.com/colbymchenry/codegraph)                   | [codegraph-nix](https://github.com/TatuMon/codegraph-nix) | `agentic.codegraph.enable` | true    |

### MCP servers
#### Locally installed
|    MCP        |     Run from     |          Enabled by            | Default                    |
|:-------------:|:----------------:|:------------------------------:|:--------------------------:|
| **Codegraph** | Installed binary | `agentic.mcp.codegraph.enable` | `agentic.codegraph.enable` |
| **Engram**    | Installed binary | `agentic.mcp.engram.enable`    | `agentic.engram.enable`    |

#### Remote
|    MCP        |                URL               |          Enabled by            | Default   |
|:-------------:|:--------------------------------:|:------------------------------:|:---------:|
| **Context7**  | https://mcp.context7.com/mcp     | `agentic.mcp.context7.enable`  | true      |
| **Atlassian** | https://mcp.atlassian.com/v2/mcp | `agentic.mcp.atlassian.enable` | true      |

### Agents
|    Name       |                                                                        Description                                                                        |
|:-------------:|:---------------------------------------------------------------------------------------------------------------------------------------------------------:|
| **Architect** | Analyzes business rules and changes, prepares complete plans without modifying code, and persists their discussion in Engram when enabled by the project. |
| **Builder**   | Implements changes after consulting Architect's analysis and plan; requires an explicit task-specific waiver to proceed without them.                     |
| **Scribe**    | Senior software analyst who documents verified system architecture, developer onboarding, and consumer-facing API and library contracts.                  |

### Commands
| Name               | Description                                                        |
|:------------------:|:------------------------------------------------------------------:|
| `git-pr`           | Prepare changes for review using the Git and Pull Request workflow |
| `worktree-cleanup` | Clean up worktrees and their branches without losing pending work  |

### Skills
| Name                        | Description                                                                                                                                                                                                                                                                                                                                                                            |
|:---------------------------:|:--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------:|
| `bruno-yaml`                | Use when creating, editing, reviewing, or troubleshooting Bruno/OpenCollection YAML files, including opencollection.yml, collection.yml, environments/*.yml, and HTTP request *.yml files.                                                                                                                                                                                             |
| `codegraph`                 | Mandatory CodeGraph workflow for reading, locating, investigating, reviewing, or understanding code, including before edits. Trigger: Any intent or request to read or investigate source code, whether or not the repository is indexed.                                                                                                                                              |
| `project-glossary`          | Consult and maintain a per-project glossary in Engram or dedicated Markdown files, selecting the backend by a .engram directory at the project/repository root. Trigger: An unfamiliar or ambiguous project/domain term, a project-specific meaning missing from context, or a request to define, register, correct or redefine a term.                                                |
| `engram-glossary-migration` | Import or export project glossary definitions between Engram and docs/glossary/*.md. Trigger: A root .engram directory coexists with Markdown glossary entries, or the user requests glossary migration/import/export. Engram to Markdown requires an explicit request.                                                                                                                |
| `engram-glossary-sync`      | Synchronize Engram and Markdown project glossary entries using each term's embedded Last modified timestamp. Trigger: ONLY an explicit user request to synchronize the two glossaries; never a normal lookup, edit, migration detection or service outage.                                                                                                                             |
| `git-pr-workflow`           | Prepare local changes for review through a safe Git workflow: branch, selective staging, conventional commit, push, and mandatory Pull Request. Trigger: when the user says "hacé el flujo Git", asks to commit/push/open a PR, or requests Git preparation for review.                                                                                                                |
| `git-worktree-workflow`     | Create an isolated Git worktree for a dedicated task without disturbing the current checkout. Trigger: when the user asks to work on an issue or task in parallel, in a dedicated worktree, or in a separate Git environment or directory with equivalent intent.                                                                                                                      |
| `worktree-cleanup`          | Safely remove unused Git worktrees and their local branches, automatically only when no pending work is found. Trigger: worktree cleanup, limpiar worktrees, eliminar worktrees inactivos, or /worktree-cleanup.                                                                                                                                                                       |
| `judgment-day`              | Parallel adversarial review protocol that launches two independent blind judge sub-agents simultaneously to review the same target, synthesizes their findings, applies fixes, and re-judges until both pass or escalates after 2 iterations. Trigger: When user says "judgment day", "judgment-day", "review adversarial", "dual review", "doble review", "juzgar", "que lo juzguen". |
| `skill-creator`             | Creates new AI agent skills following the Agent Skills spec. Trigger: When user asks to create a new skill, add agent instructions, or document patterns for AI.                                                                                                                                                                                                                       |

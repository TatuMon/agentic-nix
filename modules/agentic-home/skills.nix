{ lib, config, ... }:
{
  config = {
    programs.opencode.skills = {
      skill-creator = ../../common/skills/skill-creator;
      bruno-yaml = ../../common/skills/bruno-yaml;
      project-glossary = ../../common/skills/project-glossary;
      git-pr-workflow = ../../common/skills/git-pr-workflow;
      git-worktree-workflow = ../../common/skills/git-worktree-workflow;
      worktree-cleanup = ../../common/skills/worktree-cleanup;
      judgment-day = ../../common/skills/judgment-day;
    }
    // lib.optionalAttrs config.agentic.engram.enable {
      engram-glossary-migration = ../../common/skills/engram-glossary-migration;
      engram-glossary-sync = ../../common/skills/engram-glossary-sync;
    }
    // lib.optionalAttrs config.agentic.codegraph.enable {
      codegraph = ../../common/skills/codegraph;
    };
  };
}

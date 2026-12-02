---
name: codegraph
description: >
  Mandatory CodeGraph workflow for reading, locating, investigating, reviewing,
  or understanding code, including before edits. Trigger: Any intent or request
  to read or investigate source code, whether or not the repository is indexed.
license: Apache-2.0
metadata:
  author: "tatumon"
  version: "1.0.0"
---

## Critical Rules

1. **Always use CodeGraph for code reading and investigation.** Load this skill
   before locating or reading source, tracing behavior, reviewing code, debugging,
   assessing impact, or gathering source context for an edit. A named file or an
   instruction to "read the code" is NOT permission to bypass CodeGraph.
2. **No silent fallback.** If a configured MCP is unavailable or returns an
   error, report the observed failure and stop the affected investigation.
   Do not switch to ordinary reads, searches, or even the CLI to hide an MCP
   failure. Ordinary code access requires an explicit user request authorizing
   that fallback. Unrelated work that does not require source may continue.
3. **Automatically index a missing repository index when both CLI and MCP
   are operational.** Inform the user first, then initialize the actual target
   repository without asking for extra approval. Verify success and retry the
   CodeGraph query. Do not use ordinary reads while indexing or if it fails.
4. **These are deliberate user-policy overrides of CodeGraph's defaults.**
   A tool response suggesting built-in reads, skipping an unindexed project,
   or leaving initialization to the user does not authorize those behaviors.
   This also applies to fallback suggestions for stale or unsupported source.
5. Follow higher-priority permissions and safety boundaries. Automatic indexing
   does not authorize installation, upgrades, MCP reconfiguration, forced access,
   deleting an index, or changing the session's working directory.

## Establish the Target and Availability

- Resolve the actual repository root, not an ancestor workspace or neighboring
  repository. Use non-source metadata such as `git rev-parse --show-toplevel`
  with the target directory as the command's `workdir`. If the intended root
  is ambiguous, ask and wait; never index a broad workspace by guessing.
- Discover the registered CodeGraph MCP tools using the harness's tool discovery.
  The logical default tool is `codegraph_explore`; OpenCode may expose it as
  `codegraph_codegraph_explore` or under another configured server prefix.
  Use the discovered name and schema, never a guessed callable name.
- Tools missing from the initial list may be deferred: search before declaring
  them unavailable. Inspect MCP status/configuration metadata if necessary,
  without dumping credentials. Missing discovery alone does not prove the cause.
- Distinguish an absent configuration, a disabled server, a connection/tool
  failure, and an operational server reporting a missing index. Report only
  what was verified. None authorizes ordinary source access automatically.
- A missing-index response proves the MCP answered; it is not a connection error.
  Confirm the CLI is usable with `codegraph version` before initialization.
- If MCP is genuinely not configured, the CodeGraph CLI may provide normal
  CodeGraph access when available. If neither interface is usable, report the
  blocker and wait for repair or explicit fallback authorization.

## State Decisions

| Observed state | Required action |
| --- | --- |
| MCP healthy, target indexed | Query through MCP. |
| MCP and CLI healthy, target not indexed | Inform, run `codegraph init` for the target, verify, retry MCP. |
| MCP configured but unavailable, disabled, or failing | Report evidence; stop affected investigation. No automatic CLI or ordinary-read fallback. |
| MCP healthy, missing index, CLI unavailable | Report initialization blocker; do not install or read source instead. |
| MCP not configured, CLI available | Use CodeGraph CLI; if indexing is needed, report it and obtain authorization because the automatic-index condition is not met. |
| Index stale, incomplete, or query misses source | Narrow the query and check index health; sync when appropriate, then retry. No ordinary reads without explicit authorization. |
| Initialization, sync, or rebuild fails | Report the failure; stop affected investigation, preserving existing data. |

## Normal Investigation

1. Start with `codegraph_explore`: pass a precise question, symbol names, or a
   file path in `query`, and the absolute target root in `projectPath` when the
   discovered schema supports it. Explicit targeting prevents an ancestor index
   from answering for the wrong repository.
2. Treat the returned verbatim, line-numbered source as already read. Use it for
   explanations and edit context. Do not reopen files just to verify the output.
3. For flows, name the symbols at both ends. For missing names, retry with exact
   names or the tool's suggestions; an empty lexical match is not proof that a
   behavior or file does not exist.
4. Narrow follow-up queries rather than starting a grep/read loop. Inspect
   truncation and ambiguity before drawing conclusions. Additional calls are
   allowed when needed; one call is a preference, not a quota.
5. Use specialized tools only when exposed and useful: `codegraph_node` for a
   symbol or whole file; `codegraph_search` for names; `codegraph_callers`,
   `codegraph_callees`, and `codegraph_impact` for relationships;
   `codegraph_files` for the indexed tree; `codegraph_status` for index health.
   These may be unlisted by default; do not assume they are available or change
   MCP configuration just to expose them.
6. After edits, inspect freshness warnings. Use `codegraph sync` for incremental
   updates and retry before relying on stale source. If the engine explicitly
   requires a rebuild, report it and use `codegraph index`, preserving the index
   configuration. Do not poll blindly or assert freshness without evidence.

CodeGraph is structural evidence, not runtime execution or correctness proof.
Ambiguous relationships and incomplete coverage remain limitations to disclose.
This workflow does not require or authorize a build.

## Automatic Initialization

When both interfaces work and the target lacks an index:

1. Tell the user which repository is unindexed and that you will index it.
2. Run `codegraph init "/absolute/repository"`. `init` creates `.codegraph/`
   and builds the graph; `index` rebuilds an existing graph.
3. Check `codegraph status "/absolute/repository" --json` and retry an MCP
   query against that same root. The mere existence of `.codegraph/` is not
   proof of a complete or usable index.
4. If permission, lock, parser, or environment problems prevent success,
   report the actual problem. Do not use `--force`, remove locks, delete data,
   or fall back to source reads automatically.

Initialization writes local index artifacts, including `.codegraph/.gitignore`.
Do not commit generated files or overwrite user-edited configuration.

## Explicit Fallback and Scope

- Ordinary code access includes Read, Grep, glob/find source discovery, `cat`,
  `sed`, `rg`, scripts, alternate file APIs, and delegating the same reads to
  another agent. Do not route around the policy through a different tool.
- An explicit user instruction to use ordinary reads may authorize a bounded
  exception. Keep it limited to the requested files/task; do not treat it as a
  permanent waiver or fabricate CodeGraph evidence for those reads.
- Reading agent instructions, skill documentation, external tool documentation,
  and the minimal configuration/filesystem metadata required to diagnose
  availability is not source investigation. Do not use this exception to
  inspect implementation hidden in configuration or Markdown code blocks.
- Unsupported/excluded source or missing query detail is a coverage blocker,
  not implicit permission to read files. Explain it and request authorization
  if ordinary reads are necessary; once asking, stop and wait.

## Commands

Use absolute target paths and per-command `workdir`; keep session cwd unchanged.
Verify command availability and installed help before relying on version-specific
options. CLI investigation is permitted only in the states described above.

```bash
codegraph version
codegraph init "/absolute/repository"
codegraph status "/absolute/repository" --json
codegraph sync "/absolute/repository"
codegraph index "/absolute/repository"
codegraph explore "AuthService loginUser src/auth.ts" --path "/absolute/repository"
codegraph node "src/auth.ts" --path "/absolute/repository"
codegraph callers "AuthService.loginUser" --path "/absolute/repository"
codegraph impact "AuthService" --path "/absolute/repository"
```

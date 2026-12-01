---
name: project-glossary
description: >
  Consult and maintain a per-project glossary in Engram or dedicated Markdown files,
  selecting the backend by a .engram directory at the project/repository root.
  Trigger: An unfamiliar or ambiguous project/domain term, a project-specific meaning
  missing from context, or a request to define, register, correct or redefine a term.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "2.0.0"
---

## Critical patterns

- The workflow is global; glossary data belongs exclusively to the actual task project/repository.
- Resolve its root first (in Git, `git rev-parse --show-toplevel` with the task directory as workdir). Outside Git, use an explicitly established project root; ask if ambiguous. Do not use a multi-repository workspace as a repository root or move the session directory.
- With a `.engram/` directory at that root, use Engram exclusively for normal glossary reads/writes: one observation titled `glossary`, topic_key `glossary`, scope `project`, type `manual`. Do not create one observation per term or put it under an SDD change. If the service, tools or project binding are unavailable, report the blocker: NO Markdown fallback.
- Without root `.engram/`, assume Engram is not used: read/write one file per term under `<root>/docs/glossary/<term-slug>.md`. Do not query Engram for normal glossary work, infer opt-in from an ancestor `.engram/`, or create `.engram/` yourself. Explicit migration/synchronization requests are separate workflows.
- With root `.engram/` and existing `docs/glossary/*.md`, load `engram-glossary-migration` to import missing entries before declaring a term absent. Markdown is a migration source, not a normal write target. Do not migrate while writes are prohibited.
- Do not guess domain meanings, import definitions from another project, or silently promote old memories into canonical entries.
- Explicit user definitions authorize recording. Proposed or inferred definitions, including definitions found in external sources, require confirmation before recording. A source's authority does not establish its applicability to this project.
- Reads do not authorize writes. Respect Plan mode and other write restrictions; propose a pending update instead when writes are disallowed.
- Never claim a term was saved until the selected backend confirms success and read-back verifies it. Never retry a failed or ambiguous write blindly.

## Markdown backend

Search existing `docs/glossary/*.md` by term and synonyms, not just filename, and read matching files completely. Create the directory lazily on the first authorized term, not on consultation. Use a lowercase kebab-case filename derived from the canonical term, excluding path separators and traversal components. Inspect existing paths; never overwrite a different concept on a slug collision. Distinct meanings require context and clarification before selecting a filename. Do not write through symlinks outside the project.

Each file contains `# TERM` followed by the entry fields below. Preserve existing languages and valid metadata, including extra fields. Read again before editing and verify afterward. Do not create duplicates when a matching entry already exists. Do not commit, stage, delete or rename files automatically.

## Resolve the Engram project and artifact

Apply this section only when the selected backend is Engram, or when an explicit migration/synchronization request authorizes accessing it.

1. Detect the Engram project with `mem_current_project` using the actual task directory. Verify the binding belongs to the selected project; an ancestor's default alone is not ownership evidence for a different repository. Ask if ambiguous. Do not infer ownership from a branch name or bypass a server/session project-binding rejection.
2. Search using `mem_search(query="glossary", project=PROJECT, scope="project")`. Read candidates in full with `mem_get_observation`; verify owner, scope, title and topic_key. Snippets alone are not identity evidence. Follow any tool pagination or truncation instructions.
3. If the artifact is not found, also search for the requested term and its known synonyms in that project to locate any differently named glossary or prior definitions. Prior unstructured memories are evidence, not automatic approval to promote them into canonical definitions.
4. If identity is ambiguous, several canonical glossaries exist, lookup fails, or full content cannot be retrieved, report the problem. Do not overwrite, merge or create a duplicate as a fallback. Exhaust bounded search results before claiming absence.
5. A successful search establishing that no glossary exists permits lazy creation only when the first definition is ready and authorized. Do not create empty artifacts on consultation.

Use the exposed Engram tools through their actual registered names; discover signatures instead of assuming parameter names. For recall of prior sessions, also follow the ambient Engram recall protocol (`mem_context` first).

## Consult a term

1. Select the backend and fully read the relevant entries (the complete artifact for Engram). Match terms/synonyms using Unicode normalization, case-insensitive comparison and collapsed whitespace for matching only. Keep accents significant; preserve stored spelling. Compare context as well; ambiguous alias matches are not proof of identity.
2. If found, use its definition and context. If more than one meaning matches, ask which context applies. If the current request conflicts with the entry, surface the discrepancy instead of silently choosing a meaning.
3. If absent after the applicable migration check, explicitly say the term is not defined in this project's glossary. Ask for a definition or offer a clearly labeled proposal supported by available evidence. STOP after asking and wait for the user. If the backend could not be checked, report unavailability rather than absence.
4. A missing source or unfamiliar term must not block unrelated work. Pause only work whose correctness depends on the unresolved meaning.

## Entry format

Keep Engram entries sorted by canonical term. Synonyms are a small list (zero to five), not related concepts. Sources may be external documentation, Wikipedia, project documentation or another concrete reference; fetch and verify a source before claiming it supports a definition. Do not invent a URL. When none is provided or available, state `Not provided`.

Use this artifact structure (substitute actual values; do not persist placeholders):

```markdown
**What**: Canonical glossary of project-specific terms.
**Why**: Preserve agreed domain meanings across sessions.
**Where**: Engram project PROJECT; scope project; topic_key glossary.

## Terms

### TERM
- **Term**: TERM
- **Synonyms**: []
- **Definition**: Agreed meaning, including relevant boundaries.
- **Context**: Domain or circumstances where this meaning applies.
- **Sources**: Not provided
- **Introduced by**: Effective Git user.name, or user.email if name is absent
- **Last modified**: ISO 8601 UTC timestamp, e.g. 2026-12-01T18:00:00.000000Z
```

For Markdown, use the same fields under `# TERM`, omitting the Engram artifact wrapper. Optional `Updated by` records the latest actual editor; it does not replace `Introduced by`. For sources, use a short list of titles and URLs or local document paths/sections. Do not store secrets or unrelated personal information. Git identity is configured attribution, not verified authentication.

### Timestamp contract (shared by all three glossary skills)

- `Last modified` is the entry's last actual content/metadata edit, not a backend write/copy time. Record current UTC on creation and real edits to term, synonyms, definition, context, sources or attribution. No-op writes and reads must not bump it. Never use file mtime, checkout time or the whole Engram observation's date.
- Obtain real UTC from the environment, never invent it from the conversation date. Preserve subsecond precision when available. Compare parsed instants, not raw timestamp strings; accept valid ISO 8601 offsets and normalize to UTC without changing the instant.
- Migration/synchronization preserves the source timestamp and attribution, including `Updated by`, rather than attributing the definition to the person running the copy.
- Legacy entries may lack valid dates or original attribution: do not fabricate them from import time, current Git user, filesystem mtime or an observation-level timestamp. Preserve a missing date as `Unknown (legacy)` on a lossless initial copy; it cannot win a chronological comparison. Missing attribution requires clarification before import.
- Equal dates with different entry content, missing/invalid dates on differing copies, and implausible future dates/clock anomalies are conflicts: ask instead of guessing. A timestamp-based winner is the selected policy, not proof of semantic correctness or synchronized clocks.

## Create or redefine a term

1. Consult first. Resolve duplicates through terms and synonyms; ambiguous collisions require clarification. Do not overwrite a different concept simply because it shares an alias.
2. Obtain the explicit definition, context and any relevant synonyms/sources. Do not ask for a source if none exists. Confirm agent proposals; do not request redundant confirmation for a complete explicit user definition.
3. Resolve the introducing user's identity from effective Git configuration in the task's repository (commands below). Prefer nonempty `user.name`, then `user.email`. Outside Git, check effective global configuration. If neither is available, ask the user to provide attribution and wait. Do not infer identity from a commit author, OS login or AI identity.
4. Preserve the original `Introduced by` for existing entries. On actual edits, add/update `Updated by` from the current effective Git identity and set `Last modified` according to the timestamp contract. Keep unrelated entries and valid metadata intact. The current entry must show only the current definition, not two competing meanings. Historical versions are evidence, not second active definitions.
5. Immediately before writing, reread the full target and incorporate intervening changes. Stop on conflicting concurrent edits. Do not claim transactional locking or compare-and-swap: the exposed APIs do not promise them.
6. For Engram, first use `mem_save` with canonical title/topic_key, explicit verified project, project scope and manual type. Update an existing artifact with `mem_update` by ID and `expected_project`, preserving complete content and topic_key. Never update from a truncated read. Follow Engram's conflict-judgment protocol. For Markdown, apply the Markdown backend rules above. Write only the selected backend; do not automatically mirror it.
7. Read back the target to verify the change and preservation of prior entries. Report persistence errors or discrepancies honestly. No change is needed for an already identical entry.
8. After an established redefinition, automatically change **only the selected glossary backend**, then present these choices in the user's language and STOP:
   1. Also update affected project documentation, contracts, code and tests.
   2. Only analyze impact and report necessary changes, without modifying those artifacts/files.
   3. Only update the glossary (no further work).
   Do not silently choose an option or begin impact analysis before the response. Option 1 authorizes relevant project changes, not unrelated cleanup, destructive operations, builds, commits, pushes or changes to other projects. Preserve other applicable restrictions. Do not rewrite historical memories as though the former definition never existed. Migration and sync copy established definitions rather than introduce a new meaning; they report overwrites but do not repeatedly trigger this semantic-redefinition choice. A newly negotiated meaning still uses this flow.

## Commands

Run read-only commands with the task repository as the shell tool's `workdir`, without changing the session directory:

```sh
git config --get user.name
git config --get user.email
git rev-parse --show-toplevel
python3 -c 'from datetime import datetime, timezone; print(datetime.now(timezone.utc).isoformat(timespec="microseconds").replace("+00:00", "Z"))'
```

Outside a Git repository, use:

```sh
git config --global --get user.name
git config --global --get user.email
```

An unset key can return a nonzero exit status; distinguish that from an actual configuration error. Do not modify Git configuration to manufacture attribution.

## Verification scenarios

- Known term or synonym: return its project-specific meaning, without writing.
- Missing term: inform and clarify; do not invent a canonical definition.
- Explicit new definition: obtain attribution and current per-term timestamp; persist in the selected backend.
- Agent proposal: wait for approval before persistence.
- Redefinition: update only the glossary, preserve original introducer, offer exactly the three impact options, and wait.
- Two projects with the same term: keep definitions isolated.
- Lookup/write failure, truncated content, duplicate artifacts or ambiguous ownership: report the blocker without duplicate creation or destructive replacement.
- Root .engram present and service down: report failure; create no Markdown fallback.
- Root .engram absent, even if an ancestor has it: use docs/glossary/<term-slug>.md only.
- Root .engram plus existing Markdown: load migration and import missing definitions only; never rewrite the Markdown as part of normal work.
- Real entry edits advance Last modified; copying and identical/no-op updates preserve it.


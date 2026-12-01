---
name: engram-glossary-migration
description: >
  Import or export project glossary definitions between Engram and docs/glossary/*.md.
  Trigger: A root .engram directory coexists with Markdown glossary entries, or the
  user requests glossary migration/import/export. Engram to Markdown requires an explicit request.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0.0"
---

## Critical patterns

- Load `project-glossary` first; it owns project/root resolution, entry format, timestamps, identity, matching and backend safety. Do not duplicate or weaken those rules here.
- Migration fills missing definitions; it does NOT resolve existing divergent entries by age. Use `engram-glossary-sync` only when the user explicitly requests synchronization.
- With root `.engram/` and `docs/glossary/*.md`, automatically import missing Markdown definitions into Engram during authorized glossary work. This established policy authorizes lossless imports of existing project glossary entries, not inference of new meanings. Plan mode and read-only requests still prohibit writes.
- Without root `.engram/`, normal glossary work does not access Engram. A user can explicitly request an import/export; resolve the Engram project's ownership explicitly, especially when the directory has been removed. Never create `.engram/` to change backend selection.
- Engram → Markdown ALWAYS requires an explicit export/migration request. Export is allowed with `.engram/` present to support developers who do not use Engram; it does not change the normal backend or enable automatic mirroring.
- Copy, do not move destructively: never delete source files/observations or create commits automatically. Report that retained Markdown may become stale. Service failure blocks Engram operations; never create Markdown as a failure fallback.

## Workflow

1. Resolve the task root and direction. Automatic detection authorizes Markdown → Engram only. If the user merely asks to migrate without specifying direction and it cannot be resolved unambiguously, ask and STOP.
2. Fully read the Engram artifact and all selected `docs/glossary/*.md` source/target files. Verify both represent the same project. Inspect existing repository guidance, filesystem paths and possible slug collisions; do not follow glossary symlinks outside the project.
3. Parse the entry fields from `project-glossary`, accepting equivalent existing labels/languages when unambiguous. Preserve extra metadata. No fabricated definition, context, sources, attribution or date. Missing required semantic fields/introducer require clarification; a missing legacy date may be copied as `Unknown (legacy)` and reported. Dates with valid offsets may be normalized to UTC without changing the instant.
4. Match canonical terms and synonyms plus context. Distinct contexts, duplicate entries or alias collisions require clarification, not automatic merging. Previously documented definitions do not need redundant user approval just to copy them losslessly.
5. Classify each entry:

   | Destination state | Action |
   | --- | --- |
   | Absent, source valid and identity unambiguous | Copy entry, preserving original attribution and Last modified |
   | Equivalent content and metadata | Skip; do not refresh timestamps |
   | Present with differing content, attribution or timestamp | Keep target unchanged; report and offer explicit sync or manual resolution |
   | Ambiguous/malformed source or target | Do not write that entry; report required clarification |

6. Reread targets immediately before writing; preserve unrelated entries and user edits. Engram updates require the full artifact, ID and expected owner; Markdown export uses one term per file. Refuse truncation-based overwrites. New Engram artifacts retain the canonical title/topic_key/scope defined by `project-glossary`.
7. Read back each changed target. Report imported/exported, skipped, conflicting, legacy-undated and failed entries, plus partial completion if applicable. A second identical run should produce no changes.
8. Do not edit project docs/contracts/code/tests outside the glossary or initiate sync automatically. If asking to resolve a conflict, STOP and wait; do not continue with assumptions.

## Commands

Use read-only discovery with the task repository as workdir:

```sh
git rev-parse --show-toplevel
```

Inspect the exact root `.engram/` directory and `docs/glossary/*.md` with directory/read/glob tools. Access Engram through the discovered tools using the ownership checks in `project-glossary`.

## Verification scenarios

- Root .engram and Markdown-only term: import into Engram, preserving metadata; Markdown remains untouched.
- Explicit export with root .engram: create a missing Markdown term file; normal writes still go only to Engram.
- Export without explicit request or as a service-outage fallback: prohibited.
- Existing divergent target: no overwrite and no implicit timestamp-based sync.
- Repeated migration: no changes, no refreshed modification dates, no duplicate terms.
- Legacy date missing: preserve unknown status on a new destination; never invent a date.


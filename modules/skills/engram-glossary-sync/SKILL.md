---
name: engram-glossary-sync
description: >
  Synchronize Engram and Markdown project glossary entries using each term's embedded
  Last modified timestamp. Trigger: ONLY an explicit user request to synchronize the
  two glossaries; never a normal lookup, edit, migration detection or service outage.
license: Apache-2.0
metadata:
  author: gentleman-programming
  version: "1.0.0"
---

## Critical patterns

- Load `project-glossary` for the shared entry format, timestamp contract, ownership checks and safe writes. Load `engram-glossary-migration` for missing-entry copies; do not run its automatic import before constructing the sync comparison.
- Only an explicit synchronization request authorizes this workflow. It permits glossary writes in both Engram and `docs/glossary/*.md`, even with root `.engram/`. It does not change the normal backend selector or authorize automatic future sync.
- Compare each entry's embedded `Last modified` as a parsed instant, NEVER file mtime, Git checkout time, Engram observation dates or the sync execution time.
- Newer wins for unambiguous matching entries with differing content and reliable dates. Copy the complete winning entry, including original attribution, Updated by, extra metadata and its original timestamp. Do not stamp the copy with the current time or attribute it to the sync operator.
- A glossary sync is not a three-way merge. It can overwrite older edits; surface which terms will be overwritten and report outcomes. Do not automatically merge two different definitions or manufacture chronology.
- Preserve source records and unrelated user changes. Do not delete terms/files, stage, commit, change .engram presence, or update non-glossary documentation/code/tests.

## Workflow

1. Verify explicit sync authorization and selected project/root. If unspecified and ambiguous, ask and STOP. Resolve Engram ownership even if `.engram/` was removed; never guess another project's identity. If either backend is unreadable/unavailable, report the blocker without writes based on incomplete comparisons.
2. Fully read both backends before writing. Match terms/synonyms/context using the shared rules. Inventory matches, missing entries, malformed entries, aliases and slug collisions. Refuse ambiguous mappings rather than replacing a different concept.
3. Build a per-term comparison:

   | Comparison | Action |
   | --- | --- |
   | Entry exists in only one backend | Losslessly copy to the other using migration rules; missing date remains Unknown (legacy), never current time |
   | Same content and metadata, same timestamp | No change |
   | Same content except valid differing Last modified | Propagate the later timestamp; retain the matching content |
   | Different content and two valid, distinct, plausible timestamps | Replace the older entry with the full newer entry |
   | Different content with equal timestamps | Conflict; no guessed winner |
   | Missing/invalid dates or a clock anomaly prevents ordering | Conflict; no guessed winner or fabricated date |
   | Duplicate terms, conflicting contexts or uncertain attribution | Conflict; clarify identity before writing |

   Compare parsed instants (offsets may encode the same time). Harmless serialization differences such as field order, heading level, source wrapper or whitespace are not definition changes. Do not ignore meaningful wording, source or attribution differences. Missing/invalid dates do not prevent a no-op for otherwise identical copies, but must be reported rather than silently repaired.
4. Report the planned direction and overwrites. If conflicts require a question, ask and STOP before writing; after resolution, reread and recompute. Do not treat the newer-wins rule as authority to choose a winner when comparison is unreliable. A user-negotiated new meaning is a real edit: timestamp it and use the shared redefinition/impact-choice flow.
5. Immediately before each write, reread affected sources and targets. Recompute if either changed; stop on conflicting concurrent edits. Preserve unrelated entries, original filenames for existing concepts and valid extra fields. No transaction or cross-backend atomicity is guaranteed.
6. Apply only authorized, conflict-free changes using expected-owner Engram updates and safe dedicated Markdown files. Preserve winning timestamps exactly (or equivalent UTC normalization); never advance Last modified for copying. Follow Engram conflict-judgment instructions if returned.
7. Read back both copies and verify entry equivalence and date preservation. Report copied, overwritten (including direction), unchanged, conflicting and failed terms. If only some writes succeeded, report partial completion without blind retries or rollback of user work.
8. A repeated sync without intervening edits must be a no-op. Do not turn an explicit one-time sync into a background synchronization policy.

## Commands

Use the root detection and Git identity commands from `project-glossary`. For a read-only timestamp parsing check (substitute a real stored value):

```sh
python3 -c 'from datetime import datetime, timezone; d=datetime.fromisoformat("2026-12-01T18:00:00.123456Z".replace("Z", "+00:00")); assert d.tzinfo is not None; print(d.astimezone(timezone.utc).isoformat())'
```

## Verification scenarios

- Engram newer: update only the matching Markdown entry with Engram content/date.
- Markdown newer: update only the matching Engram entry, preserving the rest of the artifact.
- Equal instant encoded with different UTC offsets: not a later edit; differing content is a conflict.
- Missing/invalid date or future clock anomaly: no chronological overwrite.
- Same entries after one sync: no-op, including unchanged timestamps and attribution.
- No explicit sync request: normal backend selection applies; do not write the other backend.


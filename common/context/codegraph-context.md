## CodeGraph

For source investigation, load the [codegraph skill](skills/codegraph/SKILL.md) BEFORE grep/find or reading files, even when the actual target repository has no `.codegraph/` index. Resolve the target repository root first; do not use an ancestor workspace's index.

- **MCP tool** (when available): `codegraph_codegraph_explore` answers most code questions in one call — the relevant symbols' verbatim source plus the call paths between them, including dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its current line-numbered source. If it's listed but deferred, load it by name via tool search.
- **Shell**: use the CLI only in the cases permitted by the skill; it is not a fallback for a configured but failing MCP.

If the target lacks an index AND both MCP and CLI are operational, inform the user, run `codegraph init` on that repository without requiring additional approval, verify with `codegraph status`, and retry the MCP query. An absent index is not permission to read source with ordinary tools. If either interface is unavailable, follow the skill's failure/authorization rules; never silently skip CodeGraph or index an ambiguous root.

Run `codegraph sync` before relying on the graph after local edits or known external changes (such as a pull, branch switch, or another agent's edits), and when freshness warnings indicate stale data. Verify freshness and retry the query. Do not sync on every query when nothing changed; if a rebuild is explicitly required, follow the skill's `codegraph index` procedure.

OpenCode puts the MCP server's key in front of each tool's name, so it lists this tool as `codegraph_codegraph_explore` where other agents list `codegraph_explore`; if the server is registered under another key, that key replaces the first `codegraph_`.

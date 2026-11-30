# Digital Brain

`dupe` separates curated human notes from agent scratchpads and builds a live knowledge graph across notes, citations, LaTeX, and code provenance.

## Two-Zone Layout

| Zone | Location | Version Control | Purpose | Limits |
|---|---|---|---|---|
| Human Brain | `notes/` | Committed | Curated concepts (`notes/concepts/<slug>.md`), living artifacts (`notes/artifacts/<topic>.md`), `notes/MOC.md`, `notes/literature.md`, `notes/comments.md`, `notes/daily/` | Max 150 lines and 8 KB per curated note |
| Agent Blackboard | `.dupe/brain/` | Gitignored | Topic shards (`.dupe/brain/topics/<slug>.md`) and index (`.dupe/brain/blackboard.md`) for raw hypotheses, logs, and handoffs | None |

`writeCuratedBrainNote` in `backend/brain.go` rejects `YYYY-MM-DD-` filenames under `notes/artifacts/` and returns a soft advisory when a curated note exceeds 150 lines or 8 KB. `lookupProjectDir` in `backend/projects.go` resolves the project from the current working directory before falling back to `default`. `ensureProjectGitIgnore` adds `.dupe/brain/` to `.gitignore`.

## Graph Engine and Status Sync

`buildProjectBrainGraph` in `backend/brain.go` scans `notes/` and optionally `.dupe/brain/topics/` to construct the project graph:

- Parses YAML frontmatter (`type`, `status`, `tags`, `aliases`), inline `#tags`, `[[wikilinks]]`, `[[paper:<bibtex_key>]]`, LaTeX `\cite{...}` in `paper/*.tex`, and provenance entries.
- Masks inline backtick spans and fenced code blocks so syntax examples do not create ghost nodes.
- Assigns node kinds (`moc`, `concept`, `note`, `artifact`, `paper`, `tex`, `code`, `ghost`, `blackboard`) and edge kinds (`wikilink`, `cite`, `provenance`).
- Computes `TopHubs` (top 8 by backlinks), `Orphans`, `Ghosts`, `BloatedNotes`, and `BlackboardTopics`.
- Filters a `focus` node neighborhood by `depth` using breadth-first search.

The server exposes the graph at `GET /api/projects/{id}/brain` (`handleGetProjectBrain` in `backend/brain.go`) with `focus`, `depth`, and `include_agent_brain` query parameters. `regenerateProjectArtifacts` in `backend/projects.go` embeds the **Knowledge Brain Status** summary inside each project `AGENTS.md`.

## MCP Brain Tools

`backend/mcp.go` exposes five brain tools over stdio (`dupe mcp`):

- `agent_brain_post`: Appends a timestamped entry to `.dupe/brain/topics/<slug>.md` and refreshes `.dupe/brain/blackboard.md`.
- `agent_brain_read`: Reads `.dupe/brain/blackboard.md` or a topic shard with an optional keyword filter.
- `write_brain_note`: Writes a curated note under `notes/`, checks anti-bloat limits, and regenerates `AGENTS.md`.
- `agent_brain_promote`: Distills a `.dupe/brain/` topic into `notes/concepts/<slug>.md`, posts a promotion link on the topic, and regenerates `AGENTS.md`.
- `get_brain_graph`: Returns the JSON graph and health summary for the full project or a focused neighborhood.

## VS Code Extension and Herdr

`dupe-studio` surfaces the digital brain directly inside VS Code:

- `NotesAndBacklinksProvider` (`vscode-extension/src/libraryTree.ts`) populates **`dupe: Backlinks`** with Brain Health (`Garden Brain` action launching `dupe-gardener`), Incoming Backlinks, Links Out, Unlinked Mentions (1-click conversion via `dupe.linkUnlinkedMention`), Living Artifacts, Concepts, and Notes (`getAutoBrainGroups` in `vscode-extension/src/notesIndex.ts`).
- `BrainGraphPanel` (`Alt+G`, `vscode-extension/src/brainGraphPanel.ts`) provides a force-directed **Graph** view and a **Living Brain** card view with tag search, filters (`Papers`, `LaTeX`, `Artifacts`, `Ghosts`, `Agent Brain`, `Orphans`), local hop focus, Mermaid rendering, and 1-click ghost-note creation.
- Shortcuts in `vscode-extension/package.json`: `Alt+O` Quick Switcher, `Alt+N` New Note, `Alt+D` Daily Note, `Alt+T` Browse by `#tag`, `Alt+L` Insert Wikilink or Citation, and `Ctrl+Enter` Toggle Checkbox.
- `herdr/templates/dupe-gardener.md` defines the Knowledge Graph Gardener agent that promotes `.dupe/brain/` findings, trims bloated notes, and links orphans.

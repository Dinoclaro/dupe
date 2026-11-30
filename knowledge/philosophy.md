# Philosophy of dupe

`dupe` treats academic research as plain files on disk backed by a fast, deduplicated local-first paper library.

## Core Principles

1. **A project is a folder.**
   `dupe` stores manuscripts (`paper/`), code (`code/`), notes (`notes/`), diagrams (`diagrams/`), and reference text (`refs/`) as plain files on disk. Databases hold only the paper library, user accounts, and sync state.
2. **Two apps share one workspace.**
   VS Code edits code and notes with `dupe-studio`. The `dupe` binary manages the PDF library, BibTeX generation, Overleaf sync, MCP server, and web UI. Coding agents read the same folder.
3. **Local-first and offline-ready.**
   Local mode runs on a laptop with SQLite and cached PDFs. Sync tables use client-generated `UUID` keys, `updated_at` timestamps, and `deleted_at` soft-deletes.
4. **Client compute protects the home server.**
   The hosted server targets modest hardware (2015 Intel Core i7, 300 GB disk). Heavy PDF rendering, Markdown formatting, Mermaid rendering, and WASM compilation run in the browser or on the laptop.
5. **Deduplication and reproducibility come built in.**
   `dupe` hashes uploaded PDFs with SHA-256 and stores each unique file once under `storage/pdfs/`. `dupe` generates `paper/dupe_references.bib` deterministically and records script-to-figure provenance in `.dupe/provenance.json`.
6. **Quiet, zero-bloat documentation.**
   Simple fixes and questions finish in the terminal without creating files. Living artifacts (`notes/artifacts/<topic>.md`) and concept notes (`notes/concepts/<slug>.md`) stay concise, visual, and updated in place.
7. **Simple and explicit code.**
   Standard-library HTTP routing, explicit SQL queries, typed API boundaries, fail-closed input validation, and bounded subprocesses beat deep framework abstractions.

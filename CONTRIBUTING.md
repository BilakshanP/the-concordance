# Contributing to The Concordance

## Prerequisites

- [just](https://just.systems/) — command runner. Install with `brew install just`.
- [Node.js / npm](https://nodejs.org/) — for rendering Mermaid diagrams. The CLI is fetched automatically via `npx`.
- [uv](https://docs.astral.sh/uv/) — Python package manager. Install with `brew install uv`. Used for the docs site.
- [watchexec](https://watchexec.github.io/) — file watcher. Install with `brew install watchexec`. Optional, only needed for `just docs-dev`.

## Repository Layout

```
the-concordance/
├── README.md              ← Front page with master diagram and atlas index
├── GLOSSARY.md            ← All terms and definitions
├── PRINCIPLES.md          ← The ten inviolable rules
├── CONTRIBUTING.md        ← You are here
├── mkdocs.yml             ← Docs site configuration
├── justfile               ← Build and utility recipes
│
├── cosmology/             ← Core cosmological concepts
├── entities/              ← Entity classifications and details
├── structures/            ← The great landmarks
├── lore/                  ← Open questions and anomalies
│
├── diagrams/
│   ├── *.mmd              ← Mermaid diagram sources (committed)
│   └── rendered/          ← SVG output (committed, PNG gitignored)
│
└── .github/workflows/
    ├── render-diagrams.yml ← CI: auto-renders .mmd to SVG on push
    └── deploy-docs.yml     ← CI: deploys docs site to GitHub Pages
```

## Available Commands

Run `just` with no arguments to see all recipes:

### Diagrams

```
just render             # render all .mmd diagrams to SVG
just render-png         # render all .mmd diagrams to PNG (local only, gitignored)
just render-one NAME    # render a single diagram, e.g. just render-one cosmology
just clean              # remove rendered output
```

### Docs

```
just docs-build         # one-shot build of the docs site to site/
just docs-serve         # serve docs locally at http://127.0.0.1:8000
just docs-dev           # serve docs with live reload on source file changes (requires watchexec)
```

`docs-serve` does a single copy of source files and starts the MkDocs server. If you edit a source file, you need to restart it.

`docs-dev` uses `watchexec` to watch your source files (`.md`, `.svg`) and automatically syncs changes into the docs staging folder. MkDocs picks up the change and live reloads in your browser. This is the one to use day-to-day.

### Utilities

```
just check-links        # find broken internal links across all markdown files
just check-unicode      # flag non-ASCII characters not in .unicode-allowlist
just check-non-ascii    # list all non-ASCII characters (informational, no pass/fail)
```

## Viewing Diagrams

The `.mmd` files in `diagrams/` are Mermaid source files. You can view them several ways:

**On GitHub** — GitHub renders `.mmd` files natively. Push and view in the browser.

**Locally — render to SVG/PNG**
```bash
just render         # SVG output in diagrams/rendered/
just render-png     # PNG output in diagrams/rendered/
open diagrams/rendered/cosmology.svg
```

**Locally — VS Code / Cursor**
Install the "Markdown Preview Mermaid Support" or "Mermaid Preview" extension, then open any `.mmd` file and use the preview pane.

**Locally — browser**
Paste the contents of a `.mmd` file into [mermaid.live](https://mermaid.live) for instant rendering.

### Diagram authoring note

Mermaid CLI has a bug with multi-line `%%` comment blocks — they cause parse errors. Use only a single `%%` header line per `.mmd` file. Detailed notes about each diagram are in [diagrams/README.md](diagrams/README.md).

## Docs Site

The documentation is served as a static site using [MkDocs Material](https://squidfunk.github.io/mkdocs-material/). The site is deployed automatically to GitHub Pages on every push to main.

The content lives in the repo root (`cosmology/`, `entities/`, etc.), not in a `docs/` folder. MkDocs requires a `docs/` directory, so the build recipes copy files into a temporary `docs/` staging folder, build, and clean up. Both `docs/` and `site/` are gitignored.

## Content Categories

Every page should maintain three distinct categories:

- **Established principles** — Rules that the cosmology must obey. Non-negotiable.
- **Current interpretations** — How we currently understand its structures. May evolve.
- **Open questions** — Things deliberately left unanswered. Preserve room for discovery.

## Writing Guidelines

- Keep terminology consistent with [GLOSSARY.md](GLOSSARY.md). See the **Terminology Conventions** and **Pop-Culture Translation** sections there for capitalisation rules and term mappings.
- Cross-link related pages with relative paths.
- When adding a new concept, add its definition to the glossary and check whether it creates or resolves an open question.
- Do not contradict the [ten principles](PRINCIPLES.md) unless you are proposing a revision to them.
- Run `just check-links` and `just check-unicode` before committing.

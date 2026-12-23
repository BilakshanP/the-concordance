# Contributing to The Concordance

## Prerequisites

- [just](https://just.systems/) — command runner. Install with `brew install just`.
- [Node.js / npm](https://nodejs.org/) — only needed for rendering diagrams. The Mermaid CLI is fetched automatically via `npx`.

## Repository Layout

```
the-concordance/
├── README.md              ← Front page with master diagram and atlas index
├── GLOSSARY.md            ← All terms and definitions
├── PRINCIPLES.md          ← The ten inviolable rules
├── CONTRIBUTING.md        ← You are here
├── justfile               ← Build and utility recipes
│
├── cosmology/             ← Core cosmological concepts
├── entities/              ← Entity classifications and details
├── structures/            ← The great landmarks
├── lore/                  ← Open questions and anomalies
│
└── diagrams/
    ├── *.mmd              ← Mermaid diagram sources (committed)
    └── rendered/          ← SVG/PNG output (gitignored, regenerate locally)
```

## Available Commands

Run `just` with no arguments to see all recipes:

```
just                    # list available commands
just render             # render all .mmd diagrams to SVG
just render-png         # render all .mmd diagrams to PNG
just render-one NAME    # render a single diagram, e.g. `just render-one cosmology`
just clean              # remove rendered output
just check-links        # find broken internal links across all markdown files
```

## Viewing Diagrams

The `.mmd` files in `diagrams/` are Mermaid source files. You can view them several ways:

**On GitHub** — GitHub renders `.mmd` files and fenced mermaid blocks natively. Push and view in the browser.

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

## Content Categories

Every page should maintain three distinct categories:

- **Established principles** — Rules that the cosmology must obey. Non-negotiable.
- **Current interpretations** — How we currently understand its structures. May evolve.
- **Open questions** — Things deliberately left unanswered. Preserve room for discovery.

## Writing Guidelines

- Keep terminology consistent with [GLOSSARY.md](GLOSSARY.md).
- Cross-link related pages with relative paths.
- When adding a new concept, add its definition to the glossary and check whether it creates or resolves an open question.
- Do not contradict the [ten principles](PRINCIPLES.md) unless you are proposing a revision to them.

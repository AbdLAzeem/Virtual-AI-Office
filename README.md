# Virtual AI Office

A public, vendor-neutral blueprint for building a virtual office with agent layers, contracts, and deployment choices.
It defines how to assemble runtimes, personas, skills, and an event-driven operations layer without coupling to a specific company or vendor.

![Layer Stack](docs/diagrams/layer-stack.svg)

![Runtime Event Flow](docs/diagrams/runtime-event-flow.svg)

![Blueprint to Company](docs/diagrams/blueprint-to-company.svg)

## Repository layout

| Path | Purpose |
| --- | --- |
| `contracts/` | Event schema and sample events (the integration contract) |
| `docs/` | Architecture, operations engine guide, integration guide, and diagrams |
| `layers/` | Layer-by-layer notes for the six office layers |
| `scripts/` | Bootstrap scripts for cloning selected upstream components and hygiene checks |
| `templates/company-template/` | Generic starter files for a private company workspace |
| `repos.yaml` | Verified upstream repository register (URLs, licenses, default branches) |
| `LICENSES.md` | Upstream license notes and usage constraints |

## Verified component matrix

Source of truth: `repos.yaml` and `LICENSES.md` (verified 2026-12-23).

| Role | Layer | Upstream Repo | Kind | License |
| --- | --- | --- | --- | --- |
| Browser-rendered 3D office floor for visualizing agents and rooms | 01-visual-office | https://github.com/develop212/agent-floor | runtime | MIT |
| 3D rendering library used by the visual office front end | 01-visual-office | https://github.com/mrdoob/three.js | library | MIT |
| Agent persona definitions and role prompts | 02-hr-and-personas | https://github.com/msitarzewski/agency-agents | library | MIT |
| Messaging gateway and secretary routing runtime | 03-gateway-secretary | https://github.com/openclaw/openclaw | runtime | MIT |
| Optional visual workflow engine and automation runtime | 04-operations | https://github.com/n8n-io/n8n | optional-runtime | Sustainable Use License 1.0 (non-OSI) |
| Optional MCP server for authoring and inspecting n8n workflows | 04-operations | https://github.com/czlonkowski/n8n-mcp | optional-runtime | MIT |
| Local-first memory store for agent context | 05-memory | https://github.com/MemPalace/mempalace | runtime | MIT |
| Researcher CLI and skill assets for information gathering | 06-skills | https://github.com/Panniantong/Agent-Reach | library | MIT |
| UI and UX design skill | 06-skills | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill | library | MIT |
| Design quality review skill | 06-skills | https://github.com/pbakaus/impeccable | library | Apache-2.0 |
| Marketing skill collection for campaign and content work | 06-skills | https://github.com/coreyhaines31/marketingskills | library | MIT |
| Document, office, and general skill examples | 06-skills | https://github.com/anthropics/skills | library | Verify upstream (per-skill terms vary) |

Notes: `three.js` default branch is `dev`, `n8n` default branch is `master`, `mempalace` default branch is `develop`. Design skills (`ui-ux-pro-max-skill`, `impeccable`) are dev-time only, not runtime services.

## Quick start

Clone only the layers you need. Upstream repos are cloned into `vendor/` (ignored by git).

PowerShell:

```powershell
# clone selected layers
powershell -File scripts/bootstrap.ps1 -Layers 02-hr-and-personas,03-gateway-secretary,04-operations,05-memory

# include optional runtimes (n8n, n8n-mcp) only when you need them
powershell -File scripts/bootstrap.ps1 -Layers 04-operations -IncludeOptional

# run hygiene checks (no em dash/en dash, no AI fingerprints, no BOM)
python scripts/check_hygiene.py
```

Bash:

```bash
# clone selected layers
bash scripts/bootstrap.sh --layers 02-hr-and-personas,03-gateway-secretary,04-operations,05-memory

# include optional runtimes (n8n, n8n-mcp) only when you need them
bash scripts/bootstrap.sh --layers 04-operations --include-optional

# run hygiene checks
python3 scripts/check_hygiene.py
```

## Instantiating a private company repo

Use `templates/company-template/` as the starting point for a private workspace. Keep secrets and real customer data out of this public blueprint.

1. Copy `templates/company-template/` to a private location (for example, `companies/example-company/`).
2. Copy `.env.example` to `.env` and set local values.
3. Copy `rooms.example.yaml` to `rooms.yaml` and adjust rooms/personas.
4. Set `company` values and `operations.engine` in `office.config.yaml`.
5. Clone the layers you need with the bootstrap script.
6. Run `python scripts/check_hygiene.py` before sharing any derived files.

See `templates/company-template/README.md` for the template details.

## Operations engine choice

| Option | When to use | Notes |
| --- | --- | --- |
| `office-engine-rust` (default) | Default for most deployments | Single binary, no Docker required, local-first, auditable event handling (design spec in `layers/04-operations/office-engine-rust/`). |
| `n8n` + `n8n-mcp` (optional) | When you need a visual workflow editor or already run n8n | n8n is licensed under Sustainable Use License 1.0 (non-OSI, restrictions apply). n8n-mcp is MIT. Review `LICENSES.md` before use. |

Both paths use the same event contract (`contracts/event-schema.json`) so the rest of the office stays engine-agnostic.

## Documentation

- [Architecture](docs/architecture.md)
- [Operations engine](docs/operations-engine.md)
- [Integration guide](docs/integration-guide.md)
- [Diagram viewer](docs/diagrams/architecture.html)
- [Upstream licenses](LICENSES.md)
- [Blueprint license (MIT)](LICENSE)
- [Security policy](SECURITY.md)
- [Contributing](CONTRIBUTING.md)
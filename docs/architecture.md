# Architecture

Virtual AI Office is a public, vendor-neutral blueprint for running an AI office as a set of clear layers. It defines contracts and reference wiring, not a private company deployment.

## The six layers

| Layer | Folder | Purpose | Default components (from repos.yaml) |
| --- | --- | --- | --- |
| 01 Visual office | `layers/01-visual-office/` | Browser view of rooms and agent activity | agent-floor (MIT, runtime), three.js (MIT, library, default branch `dev`) |
| 02 HR and personas | `layers/02-hr-and-personas/` | Persona definitions and role prompts | agency-agents (MIT, library) |
| 03 Gateway / secretary | `layers/03-gateway-secretary/` | Message routing between channels and the office | openclaw (MIT, runtime) |
| 04 Operations | `layers/04-operations/` | Event handling, scheduling, retries, audit trail | office-engine-rust (default, in-repo spec) or optional n8n (Sustainable Use License 1.0, runtime) + n8n-mcp (MIT, optional helper) |
| 05 Memory | `layers/05-memory/` | Local-first context store for agents | mempalace (MIT, runtime, default branch `develop`) |
| 06 Skills | `layers/06-skills/` | Task skills and design/research helpers | agent-reach (MIT), ui-ux-pro-max-skill (MIT), impeccable (Apache-2.0), marketingskills (MIT), anthropics-skills (verify per-skill license; see LICENSES.md) |

Upstream license and branch details are recorded in `repos.yaml` and `LICENSES.md`.

## Runtime vs library separation

- **Runtime components** run as services or processes (agent-floor, openclaw, mempalace, and the selected operations engine). They are cloned into `vendor/` only when needed.
- **Library / skill components** provide code, prompts, or skill files that are loaded by a runtime or used during work (three.js, agency-agents, agent-reach, marketingskills, anthropics-skills). They are not long-running office daemons.
- **Dev-time only design skills** (ui-ux-pro-max-skill, impeccable) are used while building or reviewing interfaces. They are not part of the live office runtime and should not be exposed as production services.

This separation keeps the running surface small and makes it clear which pieces need hosting, secrets, or monitoring.

## PII stripping boundary

The boundary sits at the edge before events enter the shared office bus:

1. An external system (chat gateway, CRM, billing provider, webhook, or custom web app) produces a raw event.
2. An adapter validates the payload and removes PII and secrets (phone numbers, email addresses, payment card data, government IDs, street addresses, full names, auth tokens, raw message bodies).
3. The adapter emits a sanitized event that conforms to `contracts/event-schema.json`, using opaque internal IDs in `entity_ref`.
4. Only the sanitized event is published to the operations engine, visual office, memory, and logs.

Raw records stay in the source system or a private company-controlled store. The public blueprint and shared event stream carry only sanitized operational data.

## Why design skills are dev-time only

Design skills help produce and review UI work, but they do not represent office state, handle customer events, or need runtime credentials. Keeping them out of the runtime avoids unnecessary attack surface and prevents design tooling from being confused with production agent services.
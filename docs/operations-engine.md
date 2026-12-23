# Operations Engine

Layer 04 executes office work. Two paths are supported, but they share the same event contract so the rest of the blueprint stays engine-agnostic.

## Comparison

| Topic | office-engine-rust (default) | n8n + n8n-mcp (optional) |
| --- | --- | --- |
| Status | Blueprint spec in `layers/04-operations/office-engine-rust/` | Optional upstream runtime |
| Upstream | None (planned in-repo component) | n8n (`n8n-io/n8n`, default branch `master`) + n8n-mcp (`czlonkowski/n8n-mcp`, default branch `main`) |
| License | Project code (when added) should carry a clear repo license | n8n: Sustainable Use License 1.0 (non-OSI, restrictions apply). n8n-mcp: MIT. See `LICENSES.md`. |
| Runtime shape | Single binary, local-first | Node.js service + database; commonly run with containers in production |
| Docker | Not required | Optional for self-hosting, common in practice |
| Workflow style | Code/config driven handlers and schedules | Visual workflow editor with nodes |
| Best fit | Small teams wanting a simple, auditable default with minimal moving parts | Teams that already use n8n or need a visual editor and existing n8n integrations |
| Tradeoff | More engineering work up front | License and operational footprint require review |

## Default: office-engine-rust

The Rust engine is the default path described by this blueprint.

- Single binary, no Docker required.
- Accepts sanitized events over HTTP.
- Runs scheduled jobs (cron-style).
- Retries transient failures with backoff and records exhausted jobs as dead-letter.
- Writes an append-only audit record for accepted events and state changes.
- Exposes status endpoints for health checks and the visual office.

Configuration lives under `operations` in `templates/company-template/office.config.yaml` and uses environment variables from `.env` for local values.

## Optional: n8n + n8n-mcp

n8n is an optional visual workflow path. n8n-mcp is an optional MCP helper for authoring and inspecting n8n workflows during development.

Use this path only when its license fits your case. The Sustainable Use License 1.0 for n8n allows internal business and non-commercial/personal use, requires distribution to be free of charge for non-commercial purposes, and has special rules for `.ee` files (Enterprise License). Review the full note in `LICENSES.md` before enabling it.

Bootstrap clones optional runtimes only when requested:

```powershell
powershell -File scripts/bootstrap.ps1 -Layers 04-operations -IncludeOptional
```

```bash
bash scripts/bootstrap.sh --layers 04-operations --include-optional
```

## Event contract (engine-agnostic)

Both engines must accept and emit the same sanitized event envelope defined in `contracts/event-schema.json`.

Required fields:

- `event_id` (string): unique event id
- `timestamp` (RFC 3339 date-time): when the event happened
- `source` (string): emitting system (gateway, scheduler, crm-webhook, billing-webhook, etc.)
- `department` (string): owning room/department
- `agent_id` (string): stable persona/agent id
- `status` (enum): `idle`, `working`, `waiting`, `blocked`, `completed`, `error`
- `action` (string): machine-readable action name
- `summary` (string): short sanitized summary

Optional fields:

- `entity_ref` (string): opaque internal ID (no PII)
- `metadata` (object): small sanitized key/value map

Rules:

- Strip PII and secrets before publish. No phone numbers, emails, payment card data, government IDs, street addresses, full names, auth tokens, or raw message bodies.
- Use stable `department` and `agent_id` values that match the company template.
- Keep summaries short and factual.
- Treat the schema as the integration boundary: upstream systems adapt to it; office layers consume it.
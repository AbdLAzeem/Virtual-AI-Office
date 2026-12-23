# Layer 04: Operations

Execution layer. Turns events into scheduled jobs, retries failed steps, records an audit trail, and emits status back to the office.

## Two engine paths

| Path | Status | License | Use when |
| --- | --- | --- | --- |
| Rust office engine (`office-engine-rust/`) | Blueprint spec | Project code planned for this repo | Default single-binary deployment, no Docker |
| n8n (`n8n/`) | Optional | Sustainable Use License 1.0 | A team already runs n8n or needs visual workflow editing |

Both paths must emit and accept the same event envelope so other layers do not depend on the engine choice.

## Upstream components

| ID | Repository | Kind | Role |
| --- | --- | --- | --- |
| n8n | https://github.com/n8n-io/n8n | optional-runtime | Visual workflow engine |
| n8n-mcp | https://github.com/czlonkowski/n8n-mcp | optional-runtime | MCP authoring helper for n8n |

`n8n` is not MIT licensed. Read the license note in `../../LICENSES.md` before enabling it. `n8n-mcp` is MIT licensed. Both are skipped by the bootstrap scripts unless optional runtimes are requested.

## Shared event envelope

```json
{
  "id": "evt_0001",
  "type": "task.requested",
  "source": "gateway-secretary",
  "room": "operations",
  "actor": "persona:operations-coordinator",
  "timestamp": "2026-01-01T00:00:00Z",
  "idempotency_key": "msg-123",
  "payload": {
    "summary": "Example task"
  }
}
```

Rules:

- `id` is unique per event. `type` uses a dot-separated namespace.
- `room` must match a room id in `rooms.yaml`.
- `actor` is a service or persona id, never a real person's name.
- `idempotency_key` prevents duplicate processing across retries.
- `timestamp` is UTC ISO 8601.
- `payload` must already have PII and secrets removed before publish.

## Core duties

- Accept events over HTTP and validate the envelope.
- Schedule time-based work with cron expressions.
- Retry transient failures with backoff and move exhausted jobs to a dead-letter state.
- Write an append-only audit record for every accepted event and state change.
- Expose status endpoints for the visual office and health checks.

## Configuration

Engine settings live under `operations` in `templates/company-template/office.config.yaml`, with environment overrides from `.env`. Retry and retention defaults are defined there.

## Cloning

```powershell
powershell -File scripts/bootstrap.ps1 -Layers 04-operations -IncludeOptional
```

```bash
bash scripts/bootstrap.sh --layers 04-operations --include-optional
```

Without the optional flag, these scripts clone nothing for this layer until the Rust engine source exists. When it exists, it belongs in `office-engine-rust/` and uses the `runtime` kind.

## Subfolders

- `office-engine-rust/README.md`: design spec for the default single-binary engine.
- `n8n/README.md`: optional alternative and its license boundary.

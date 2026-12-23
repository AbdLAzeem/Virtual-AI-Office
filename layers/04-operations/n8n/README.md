# n8n Alternative (Optional)

Optional path for teams that prefer visual workflow editing. n8n can replace the Rust office engine for scheduling and routing, provided it emits and accepts the same event envelope.

## License first

n8n is licensed under the Sustainable Use License 1.0, not MIT. Read the full note in `../../LICENSES.md`. In short: internal business or non-commercial use, free non-commercial distribution only, and `.ee` files require an n8n Enterprise License. If those terms do not fit your use case, use the Rust engine path or another tool.

## Contract

- Input: webhook `POST /webhook/office/events` receives the shared event envelope from `../README.md`.
- Validation: check required fields, reject unknown room ids, and require an `idempotency_key`.
- Output: every completed or failed run emits an event with the same envelope fields back to the event bus.
- Errors: a separate error workflow writes a `job.failed` event. Keep credentials in n8n credentials, never in exported JSON.
- Database: use a dedicated n8n database and encryption key. Keep backups outside the repository.

## Suggested workflows

| Workflow | Trigger | Result event |
| --- | --- | --- |
| Event intake | Webhook | `event.accepted` |
| Room router | Execute Workflow trigger | `task.assigned` |
| Scheduled digest | Cron | `report.ready` |
| Error handler | Error Trigger | `job.failed` |

## Event example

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

## Authoring helper

`n8n-mcp` is an optional MIT-licensed MCP server that can inspect node documentation and help draft workflows. Treat it as a development tool and do not expose it to untrusted networks.

## Before enabling

- Confirm the license terms fit your organization.
- Export workflow JSON only after removing instance URLs, credential ids, and sample personal data.
- Test retry behavior with an error workflow before connecting live channels.
- Keep audit records outside n8n exports, in the append-only store defined for the office.

## Status

Blueprint only. No workflow JSON is included yet.

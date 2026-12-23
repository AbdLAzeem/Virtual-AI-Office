# Integration Guide

This guide shows how to connect external systems to the Virtual AI Office without coupling the blueprint to any vendor or private company setup.

## Goal

Every external system talks to the office through a small adapter that emits sanitized events conforming to `contracts/event-schema.json`. The office never needs direct access to raw customer records.

## Integration pattern

1. **Receive** a trigger from an external system (web form, CRM webhook, billing webhook, chat gateway, internal tool).
2. **Validate** the input and map it to the event schema.
3. **Strip PII and secrets** before the event leaves the adapter.
4. **Publish** the sanitized event to the operations engine (HTTP endpoint, queue, or engine-native trigger).
5. **Handle** the event in the selected operations engine and emit follow-up status events using the same schema.

## Field mapping

| External concept | Event field | Guidance |
| --- | --- | --- |
| Event identifier | `event_id` | Generate a unique id (prefixes like `evt_` are fine). |
| Time | `timestamp` | RFC 3339 UTC (example: `2026-01-02T09:00:00Z`). |
| Origin system | `source` | Use a stable name like `gateway`, `crm-webhook`, `billing-webhook`, `scheduler`. |
| Owning room | `department` | One of your configured rooms (executive, sales, operations, finance, support, marketing). |
| Responsible agent | `agent_id` | Stable persona id from your roster, not a real person name. |
| State | `status` | `idle`, `working`, `waiting`, `blocked`, `completed`, or `error`. |
| Action | `action` | Short machine-readable name such as `lead.triage` or `invoice.review`. |
| Human summary | `summary` | Short, factual, sanitized. |
| Record reference | `entity_ref` | Opaque internal ID only (`lead_1042`, `ticket_7781`). |
| Extra context | `metadata` | Small scalar values only; no PII, no secrets, no raw payload dumps. |

## Connecting common sources

### Web platform or internal app

- Add a server-side adapter endpoint (for example, `/integrations/events`).
- Accept only the data needed to create the event.
- Store raw business data in your own system; emit only the sanitized event to the office.

### CRM

- Configure a CRM webhook to call your adapter.
- Map CRM object IDs to `entity_ref` (opaque internal or CRM record ID that is not PII).
- Map pipeline stage changes to `action` and `status` values.
- Never forward contact names, emails, phone numbers, or message bodies.

### Billing provider

- Receive billing webhooks in an adapter with signature verification.
- Emit events such as `invoice.review`, `payment.requested`, or `payment.failed` with amount buckets or internal invoice IDs in metadata.
- Never include card numbers, bank details, billing addresses, or customer names.

### Chat gateway (secretary)

- The gateway normalizes inbound messages and routes them to the right department.
- The adapter strips message content and personal identifiers, then emits an event like `message.received` with an internal conversation reference.
- Keep routing credentials in local environment variables (`.env`), not in templates or committed files.

## PII stripping checklist

Before publishing an event, confirm the payload has none of the following:

- phone numbers
- email addresses
- payment card or bank account numbers
- government ID numbers
- street addresses
- full personal names
- authentication tokens or API keys
- raw message bodies or attachments

If a value is needed for follow-up, store it in a private system and pass only an opaque reference.

## Example

Incoming CRM webhook (private, not sent to the office):

```json
{
  "contact_name": "private",
  "contact_email": "private",
  "lead_id": "1042",
  "stage": "new"
}
```

Sanitized office event:

```json
{
  "event_id": "evt_sales_0002",
  "timestamp": "2026-01-02T09:05:12Z",
  "source": "crm-webhook",
  "department": "sales",
  "agent_id": "sales-coordinator",
  "status": "completed",
  "action": "lead.triage",
  "summary": "New inbound lead record triaged and routed for proposal drafting.",
  "entity_ref": "lead_1042",
  "metadata": {
    "source_channel": "web-form",
    "score": 72
  }
}
```

## Validation

Validate every outgoing event against `contracts/event-schema.json` before publishing. The sample events in `contracts/sample-events.json` show the expected shape.
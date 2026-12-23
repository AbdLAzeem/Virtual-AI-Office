# Layer 03: Gateway and Secretary

Message intake and routing layer. The gateway connects internal chat and mail channels to the operations engine, and the secretary role turns messages into structured requests.

## Upstream component

| ID | Repository | Kind | Role |
| --- | --- | --- | --- |
| openclaw | https://github.com/openclaw/openclaw | runtime | Messaging gateway |

MIT licensed, default branch `main`. See `../../LICENSES.md`.

## Responsibilities

- Receive messages from approved channels and normalize sender, channel, thread, and text.
- Authenticate channel webhooks and reject unsigned or stale requests.
- Route requests to rooms through the secretary: classify intent, pick a room, create an event.
- Strip personal data before forwarding text to the event bus, memory, or audit log.
- Hold channel credentials outside the repository in `.env` or the host secret store.

## Message to event mapping

The gateway publishes the shared event envelope described in `../04-operations/README.md`.

| Message field | Event field | Rule |
| --- | --- | --- |
| Channel message id | `idempotency_key` | Required, used to drop duplicate deliveries |
| Channel and thread | `source` | For example `gateway-secretary` |
| Mapped room | `room` | Must exist in `rooms.yaml` |
| Sender role | `actor` | Use a role or persona id, not a personal name |
| Sanitized text | `payload.summary` | Strip PII and secrets first |

## Secretary routing rules

- Route known commands by room mention or channel mapping.
- Use an intent classifier only when the room is ambiguous.
- Ask for clarification instead of guessing on finance, billing, legal, or external sends.
- Require explicit approval for outbound messages and payment actions.
- Record the routing decision and reason, not the raw message body.

## Failure handling

- Return a quick acknowledgment to the channel, then process asynchronously.
- Send transient failures to the operations retry queue.
- Drop malformed events with a logged reason and no retry.
- Never echo tokens, webhook secrets, or full message payloads into logs.

## Configuration

- `GATEWAY_BASE_URL`: local gateway address.
- `GATEWAY_API_TOKEN`: local service token, placeholder in `.env.example`.
- `GATEWAY_CHANNELS`: comma-separated channel list, such as `internal-chat,email`.
- `GATEWAY_ROUTING_MODE`: `rules` or `rules-with-classifier`.

## Cloning

```powershell
powershell -File scripts/bootstrap.ps1 -Layers 03-gateway-secretary
```

```bash
bash scripts/bootstrap.sh --layers 03-gateway-secretary
```

Clones land in `vendor/03-gateway-secretary/` and are ignored by git.

## Status

Blueprint only. Channel adapters and secretary routing are not implemented in this repository yet.

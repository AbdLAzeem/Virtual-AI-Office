# Layer 05: Memory

Local-first memory for agent context. Memory stores durable facts, preferences, and summaries that personas can retrieve across sessions. It is not a transcript dump.

## Upstream component

| ID | Repository | Kind | Role |
| --- | --- | --- | --- |
| mempalace | https://github.com/MemPalace/mempalace | runtime | Local-first memory store |

MIT licensed, default branch `develop`. See `../../LICENSES.md`.

## Responsibilities

- Store memory on local disk by default (`MEMORY_DATA_DIR` or `memory.data_dir` in `office.config.yaml`).
- Tag each record with `company`, `room`, `persona`, `source_event_id`, and `created_at`.
- Write through a single ingestion path that applies PII stripping and secret redaction before storage.
- Retrieve by room, persona, and recency. Do not mix rooms unless a policy allows it.
- Support delete-by-subject and retention limits so stored data can be removed on request.

## What to store

- Approved preferences and standing instructions
- Short summaries of completed tasks
- Links to audit entries and events, not copies of raw messages
- Room-level decisions with owner and date

## What not to store

- Passwords, tokens, keys, or session cookies
- Raw customer messages, contact details, or payment data
- Unredacted build logs or support attachments
- Temporary scratch output from a single run

## Integration

The operations engine calls memory adapters after PII stripping. The gateway and visual layer never write to memory directly. Persona prompts fetch context through a read API scoped to the current room. A write must reference a valid `source_event_id` so memory entries can be traced to the audit log.

## Configuration

- `MEMORY_DATA_DIR`: local directory for the memory store.
- `MEMORY_RETENTION_DAYS`: default retention window, for example `180`.
- `MEMORY_LOCAL_ONLY`: keep `true` unless a reviewed remote backend is configured.

## Cloning

```powershell
powershell -File scripts/bootstrap.ps1 -Layers 05-memory
```

```bash
bash scripts/bootstrap.sh --layers 05-memory
```

Clones land in `vendor/05-memory/` and are ignored by git.

## Status

Blueprint only. Memory adapters and retention jobs are not implemented in this repository yet.

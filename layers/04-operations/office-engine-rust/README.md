# Rust Office Engine (Blueprint)

Status: design specification only. This folder contains no Rust source, Cargo manifest, or compiled binary yet. The sections below define the target implementation.

## Goals

- One static binary that runs as a local service or on a single server.
- No Docker requirement. Install by copying the binary and a config file.
- Async HTTP service built on `axum` and `tokio`.
- Cron scheduling, a persistent retry queue, and an append-only audit log.
- SQLite by default; PostgreSQL for shared or larger deployments.
- Same event envelope as the optional n8n path.

## Process model

- Single process. Listener, scheduler, and worker loop run as tokio tasks.
- Graceful shutdown on SIGINT or SIGTERM: stop accepting requests, finish in-flight work, release queue leases.
- Config from `office.config.yaml` plus environment overrides. Fail fast on invalid config.

## HTTP surface (axum)

| Method | Path | Purpose |
| --- | --- | --- |
| GET | /healthz | Liveness check |
| GET | /readyz | Database and queue readiness |
| POST | /api/events | Validate and accept an event envelope |
| GET | /api/events/:id | Fetch event status |
| GET | /api/jobs | List pending, running, and dead-letter jobs |
| POST | /api/jobs/:id/retry | Move a dead-letter job back to pending |
| POST | /api/jobs/:id/cancel | Cancel a pending job |
| GET | /api/audit | Query append-only audit records |
| GET | /api/rooms | Room list from `rooms.yaml` |
| GET | /api/state | Current agent and task state for the visual layer |

Auth uses a bearer token from the environment for write endpoints. Read endpoints bind to localhost unless configured otherwise.

## Scheduler

- Cron expressions stored in config or the `scheduled_jobs` table.
- Timezone from company config. Store all timestamps in UTC.
- Each fire creates a queued job with a deterministic key (`schedule_id` plus fire time) to prevent duplicates on restart.
- Missed fires during downtime follow a configurable catch-up policy: skip, run once, or run all.

## Retry queue

Table `job_queue`: id, event_id, kind, payload, state, attempts, max_attempts, run_after, lease_until, last_error, created_at, updated_at.

States: `pending`, `running`, `succeeded`, `dead_letter`, `cancelled`.

- Workers claim a batch with a short lease (`lease_until`) to avoid double execution.
- Backoff is exponential from `base_delay_seconds`, capped by `max_delay_seconds`, with small jitter.
- Retry transient failures such as timeouts, HTTP 429, and HTTP 5xx. Do not retry validation errors or explicit denials.
- After `max_attempts`, move to `dead_letter` and keep the last error for inspection.
- Expired leases return jobs to `pending` with an attempt increment.

## Append-only audit log

Table `audit_log`: id, recorded_at, actor, action, event_id, room, payload_hash, payload, previous_hash, entry_hash.

- Insert only. The application database role has no update or delete grant on this table.
- Hash chain over canonical record fields. An optional signing key from the environment adds tamper evidence.
- PII stripping runs before hashing and insert. Raw input is never stored.
- Retention uses sealed export segments and partition rotation, not row edits.
- Reads are filtered and paginated. Bulk export requires an admin token.

## Storage

- SQLite: single file, WAL mode, busy timeout, one writer task to reduce lock contention.
- PostgreSQL: same schema, `SELECT ... FOR UPDATE SKIP LOCKED` for job claiming, advisory lock for migrations.
- Migrations are embedded in the binary and run at startup when enabled.

## Jobs and adapters

Workers execute typed jobs: HTTP call, webhook delivery, notification, and memory write. Outbound integrations use placeholder URLs from config (`crm-system`, `billing-provider`). Every adapter receives already-stripped payloads. Adapters must be idempotent because at-least-once delivery is expected.

## Packaging

- Target binaries for Linux x86_64, macOS arm64 and x86_64, and Windows x86_64.
- Ship the binary, `office.config.yaml`, `rooms.yaml`, and a systemd unit example outside the repo.
- No container image is required. Operators who want containers can wrap the binary themselves.

## Non-goals

- Visual workflow editing. Use the n8n path if needed.
- Model hosting or prompt tuning.
- Multi-tenant billing.

## Build order

1. Config loader and axum skeleton with health endpoints.
2. SQLite schema, event ingest, and audit insert path.
3. Scheduler and retry worker with lease and backoff.
4. State and rooms endpoints for the visual layer.
5. PostgreSQL backend.
6. Packaging and install notes.

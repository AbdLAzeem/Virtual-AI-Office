# Layer 01: Visual Office

Browser-based 3D view of the office. Rooms from `rooms.yaml` are rendered as floor spaces, and agent activity from the operations event bus is shown on top.

## Upstream components

| ID | Repository | Kind | Role |
| --- | --- | --- | --- |
| agent-floor | https://github.com/develop212/agent-floor | runtime | Floor scene and room layout |
| three-js | https://github.com/mrdoob/three.js | library | 3D rendering library |

`three.js` uses `dev` as its default branch. Both projects are MIT licensed; see `../../LICENSES.md`.

## Responsibilities

- Load room definitions from the company template (`rooms.yaml`) and map room ids to scene anchors.
- Subscribe to office events as read-only data and show agent presence, handoffs, and task states.
- Keep rendering client-side. No credentials belong in the browser bundle.
- Consume a sanitized state feed. Never send raw customer data or message bodies to the view.

## Integration contract

The visual layer reads room and agent state from the operations engine:

- `GET /api/rooms` returns room ids, display names, and layout hints.
- `GET /api/state` returns agent positions, room assignments, and short task summaries.
- Optional WebSocket at `/api/stream` pushes the same state objects.

Event payload rules are defined in `../04-operations/README.md`. Keep labels generic or company-local; do not hard-code vendor names.

## Cloning

```powershell
powershell -File scripts/bootstrap.ps1 -Layers 01-visual-office
```

```bash
bash scripts/bootstrap.sh --layers 01-visual-office
```

Clones land in `vendor/01-visual-office/` and are ignored by git. This layer is optional for backend-only deployments.

## Configuration

- `VISUAL_OFFICE_STATE_URL`: base URL for the state API.
- `VISUAL_OFFICE_ROOMS_FILE`: path to `rooms.yaml`.
- `VISUAL_OFFICE_REFRESH_MS`: polling interval when streaming is not used.

## Status

Blueprint only. No front-end bundle is built or shipped from this repository yet.

# Layer 02: HR and Personas

Agent definitions that give each room its roles, instructions, and boundaries. The upstream repository is a source of persona patterns; each company workspace keeps its own approved roster.

## Upstream component

| ID | Repository | Kind | Role |
| --- | --- | --- | --- |
| agency-agents | https://github.com/msitarzewski/agency-agents | library | Persona definitions and role prompts |

MIT licensed, default branch `main`. See `../../LICENSES.md`.

## Responsibilities

- Maintain a roster that maps personas to rooms from `rooms.yaml`.
- Store persona prompts, allowed tools, and escalation rules as plain text or YAML.
- Keep persona ids stable so events, memory records, and audit entries can reference them.
- Review personas before enabling external actions such as email, billing, or publishing.
- Keep upstream license notices when adapting persona text.

## Roster shape

```yaml
personas:
  - id: chief-of-staff
    display_name: Chief of Staff
    rooms: [executive]
    prompt_file: prompts/chief-of-staff.md
    skills: [agent-reach, anthropics-skills]
    tools: [calendar_read, notes_write]
    approvals: [outbound_send, payment_action]
```

Each persona needs an id, display name, home rooms, prompt file, allowed skills, allowed tools, and the actions that require human approval. Load the roster through the operations engine; do not hard-code persona prompts in event handlers.

## Boundaries

- Personas never hold credentials directly. Tool adapters use service credentials from the host environment.
- Persona instructions must not override the PII stripping rule in `SECURITY.md`.
- Finance, executive, and outbound messaging actions require approval unless a company policy says otherwise.
- Use synthetic examples in public files, never real employee names or records.

## Cloning

```powershell
powershell -File scripts/bootstrap.ps1 -Layers 02-hr-and-personas
```

```bash
bash scripts/bootstrap.sh --layers 02-hr-and-personas
```

Clones land in `vendor/02-hr-and-personas/` and are ignored by git.

## Status

Blueprint only. The persona registry and prompt loader are not implemented in this repository yet.

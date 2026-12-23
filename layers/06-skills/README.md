# Layer 06: Skills

Reusable instruction packs and CLI helpers that extend what personas can do. Skills are loaded by an agent runtime or used by developers; they do not add background services to the office.

## Upstream components

| ID | Repository | Kind | Mode | License |
| --- | --- | --- | --- | --- |
| agent-reach | https://github.com/Panniantong/Agent-Reach | library | Agent and CLI | MIT |
| ui-ux-pro-max-skill | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill | library | Development-time only | MIT |
| impeccable | https://github.com/pbakaus/impeccable | library | Development-time only | Apache-2.0 |
| marketingskills | https://github.com/coreyhaines31/marketingskills | library | Agent skill | MIT |
| anthropics-skills | https://github.com/anthropics/skills | library | Agent skill | Verify upstream |

All repositories use `main` as their default branch. See `../../LICENSES.md` for the `anthropics/skills` note.

## Key distinction: dev-time tools

`ui-ux-pro-max-skill` and `impeccable` are design and review aids used while building or auditing the office interface. They are not live server daemons, are not called by office events, and should not be deployed to production hosts. Keep them in developer environments.

The other skill packs can be loaded by personas at runtime, subject to room permissions and approval rules.

## Using skills

- Store approved skill packs in the private company workspace, not in this public repo.
- Record each skill's source URL, version or commit, and license notice.
- Limit tool permissions per room. Finance and executive rooms need explicit approval for outbound actions.
- Strip PII and secrets from any example or fixture shipped with a skill.
- Route requests that need live data through approved tools, not ad hoc scripts.

## anthropics/skills note

The repository has no top-level license file detected by the GitHub API. Its README states that many skills are Apache 2.0, and individual skill folders include `LICENSE.txt` files (for example `docx`, `pdf`, `pptx`, `xlsx`, and `algorithmic-art`). Verify the license in each skill folder before use, and keep the entry marked "Verify upstream" until a repository-level license appears.

## Cloning

```powershell
powershell -File scripts/bootstrap.ps1 -Layers 06-skills
```

```bash
bash scripts/bootstrap.sh --layers 06-skills
```

Clones land in `vendor/06-skills/` and are ignored by git. Development-time design skills can be cloned only on developer machines.

## Status

Blueprint only. Skill installation and per-room permission checks are not implemented in this repository yet.

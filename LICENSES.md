# Upstream License Register

All entries were checked through the GitHub REST API on 2026-12-23. Upstream license texts are not copied into this repository; each project keeps its own license. Re-check the source repository before redistributing code or binaries.

| ID | Repository | Layer | Kind | License (GitHub API unless noted) | Default branch |
| --- | --- | --- | --- | --- | --- |
| agent-floor | https://github.com/develop212/agent-floor | 01-visual-office | runtime | MIT | main |
| three-js | https://github.com/mrdoob/three.js | 01-visual-office | library | MIT | dev |
| agency-agents | https://github.com/msitarzewski/agency-agents | 02-hr-and-personas | library | MIT | main |
| openclaw | https://github.com/openclaw/openclaw | 03-gateway-secretary | runtime | MIT | main |
| n8n | https://github.com/n8n-io/n8n | 04-operations | optional-runtime | Sustainable Use License 1.0 (API reports "Other"; read from LICENSE file) | master |
| n8n-mcp | https://github.com/czlonkowski/n8n-mcp | 04-operations | optional-runtime | MIT | main |
| mempalace | https://github.com/MemPalace/mempalace | 05-memory | runtime | MIT | develop |
| agent-reach | https://github.com/Panniantong/Agent-Reach | 06-skills | library | MIT | main |
| ui-ux-pro-max-skill | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill | 06-skills | library | MIT | main |
| impeccable | https://github.com/pbakaus/impeccable | 06-skills | library | Apache-2.0 | main |
| marketingskills | https://github.com/coreyhaines31/marketingskills | 06-skills | library | MIT | main |
| anthropics-skills | https://github.com/anthropics/skills | 06-skills | library | Verify upstream (no repository-level license detected; per-skill terms vary) | main |

## n8n license note

`n8n-io/n8n` is not licensed under MIT or any OSI-approved license. Its LICENSE file defines the Sustainable Use License, version 1.0, with these terms:

- Branches other than the main branch (`master`) are not licensed.
- Source files with `.ee.` in the filename or `.ee` in a directory name are excluded from the Sustainable Use License and require a valid n8n Enterprise License.
- Third-party components keep the licenses provided by their own owners.
- Other content is available under the Sustainable Use License 1.0.
- You may use, copy, distribute, make available, and prepare derivative works of the software only for your own internal business purposes or for non-commercial or personal use.
- You may distribute the software or provide it to others only free of charge and only for non-commercial purposes.
- You may not alter, remove, or obscure any licensing, copyright, or other notices.
- Use of the licensor's trademarks is subject to applicable law.
- The patent license ends if you or your company make a patent claim that the software infringes, or contribute to infringement of, any patent.
- Anyone who receives a copy from you must also receive these terms. Modified copies must carry a prominent notice stating that you changed the software.
- The license terminates automatically on violation. The licensor can reinstate it after written notice if you stop all violations within 30 days. A later violation after reinstatement terminates the license permanently.
- As far as the law allows, the software comes as is, without warranty or condition, and the licensor is not liable for damages arising from these terms or the use or nature of the software.

If these terms do not fit your use case, use the Rust office engine path instead of n8n. The optional `n8n-mcp` helper is MIT licensed, but it works with n8n and does not change n8n's own terms.

## anthropics/skills note

GitHub reports no repository-level license for `anthropics/skills`. The repository README says many skills are Apache 2.0 and notes that the document skills (`docx`, `pdf`, `pptx`, `xlsx`) are Apache 2.0. Per-skill `LICENSE.txt` files exist; `docx`, `pdf`, `pptx`, `xlsx`, and `algorithmic-art` were checked and contain the Apache License 2.0 text. Because terms can vary by folder and a repository-level license may be added later, the entry stays marked "Verify upstream". Check the `LICENSE.txt` in each skill folder before copying or redistributing content.

## Usage notes

- `ui-ux-pro-max-skill` and `impeccable` are development-time design aids, not runtime services.
- Keep license notices with any copied persona prompts, skill files, or workflow exports.
- Do not commit cloned upstream repositories to this project. `vendor/` is ignored by git.

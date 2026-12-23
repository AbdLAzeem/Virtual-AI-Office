# Company Template

Starter files for a private company workspace. Copy this folder outside the public repository or into an ignored local directory, then replace placeholders for one company.

## Files

| File | Purpose |
| --- | --- |
| `.env.example` | Environment variables for local services and integrations |
| `office.config.yaml` | Office, gateway, operations, memory, skills, and security settings |
| `rooms.example.yaml` | Six starter rooms: executive, sales, operations, finance, support, marketing |

## Setup

1. Copy the folder to a private location, for example `companies/example-company/`.
2. Copy `.env.example` to `.env` and set local values. Never commit `.env`.
3. Copy `rooms.example.yaml` to `rooms.yaml` and adjust room names, personas, and channels.
4. Update `office.config.yaml` with the company name and engine choice (`rust-office-engine` or `n8n`).
5. Clone only the layers you need:

   ```powershell
   powershell -File scripts/bootstrap.ps1 -Layers 02-hr-and-personas,03-gateway-secretary,04-operations,05-memory
   ```

6. Run the hygiene check before sharing any derived files:

   ```powershell
   python scripts/check_hygiene.py
   ```

## Rules

- Replace every placeholder with a generic value or a local secret. Real customer names, emails, and account ids stay out of files.
- Keep `security.require_pii_stripping: true` and `security.allow_real_customer_data: false` in shared templates.
- Room ids should stay stable after launch. Add new rooms instead of renaming active ones.
- Persona ids in `rooms.example.yaml` are placeholders; map them to your roster from layer 02.
- If the n8n path is selected, review the Sustainable Use License 1.0 note in `../../LICENSES.md` first.

## Placeholders used

`example-company`, `company-platform`, `crm-system`, `billing-provider`, `your-domain.example`.

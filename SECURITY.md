# Security Policy

## Secrets

Do not commit secrets to this repository. This includes API keys, access tokens, passwords, private keys, webhook URLs with embedded tokens, session cookies, and connection strings with credentials.

- Keep real values in a local `.env` file. `.env` is ignored by git.
- Use `.env.example` and `templates/company-template/.env.example` for placeholders only.
- Load secrets from environment variables or a local secret store at runtime.
- If a secret is committed by mistake, rotate it immediately, remove it from the working tree, and clean git history before pushing.

## PII stripping rule

Public files must not contain personal data or customer data. This applies to configs, docs, workflow exports, logs, fixtures, screenshots, and commit messages.

Strip or replace:

- Names, email addresses, phone numbers, postal addresses, and account numbers
- Customer or vendor names, domain names, and internal hostnames
- Message contents, transcripts, tickets, and support attachments
- IP addresses, device identifiers, and location data
- Employee records and performance notes

Use synthetic placeholders such as `example-company`, `customer-123`, `user@example.com`, and `your-domain.example`. When in doubt, leave the data out.

The operations engine must apply the same stripping step before writing payloads to the audit log or memory store. `office.config.yaml` sets `security.require_pii_stripping: true` by default.

## Reporting a vulnerability

Do not open a public issue for a security problem. Report it privately through the repository's GitHub security advisory form, or contact the maintainers at `security@example-company.example` with:

- Affected file, layer, or script
- Steps to reproduce and potential impact
- Any suggested fix or mitigation

Maintainers will acknowledge reports on a best-effort basis, keep details private until a fix or mitigation is available, and credit reporters who want to be named.

## Scope

This policy covers the blueprint files in this repository. Upstream projects listed in `repos.yaml` have their own security policies; report issues in those projects to their maintainers.

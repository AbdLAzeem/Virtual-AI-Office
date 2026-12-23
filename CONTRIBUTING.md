# Contributing

Keep this repository public, vendor-neutral, and free of real company or client data. This blueprint describes wiring between upstream projects; it does not vendor their code.

## Ground rules

- Use generic placeholders only: `example-company`, `company-platform`, `crm-system`, `billing-provider`, `your-domain.example`.
- Never commit secrets, customer data, or personal data. See `SECURITY.md`.
- Do not use em dash or en dash characters. Use a hyphen, comma, colon, or parentheses instead.
- Do not use zero-width characters, byte order marks, or soft hyphens.
- Avoid AI fingerprint phrasing and marketing filler words. The blocked phrase list lives at the top of `scripts/check_hygiene.py`.
- Write plain engineering prose. Keep files short and specific.
- Do not commit cloned upstream repositories. `vendor/` is ignored.

## Updating repos.yaml

`repos.yaml` is the single source of truth for upstream repositories used by the bootstrap scripts and the layer docs.

1. Check the repository through the GitHub REST API with a descriptive User-Agent header:

   ```powershell
   $headers = @{ 'User-Agent' = 'virtual-ai-office-blueprint' }
   Invoke-RestMethod -Uri 'https://api.github.com/repos/<owner>/<repo>' -Headers $headers |
     Select-Object full_name, default_branch, @{n='license';e={$_.license.spdx_id}}
   ```

2. Record the verified `license` and `default_branch` in `repos.yaml`. If the license cannot be verified, write `Verify upstream` and explain why in `notes`.
3. Use only these values for `kind`: `runtime`, `library`, `optional-runtime`.
4. Keep IDs unique and lowercase with hyphens. The bootstrap scripts rely on `id`, `url`, `layer`, `kind`, and `default_branch`.
5. Update the `verified_on` date in `repos.yaml`.
6. Update `LICENSES.md` in the same change so the table matches `repos.yaml`.
7. If a repository has a non-standard license, describe the actual terms in `LICENSES.md`, not just the API label.

## Hygiene check

Run the checker before committing:

```powershell
python scripts/check_hygiene.py
```

The script exits 0 when clean and 1 when it finds a problem. It scans text files in the repository working tree for non-ASCII dash characters, zero-width characters, byte order marks, soft hyphens, and the AI fingerprint phrase list. It skips the script file itself because the phrase list is defined there.

To add one-off blocked terms without editing the script, pass a comma-separated list:

```powershell
$env:FORBIDDEN_TERMS = 'internal-client,secret-project'
python scripts/check_hygiene.py
```

## Bootstrap scripts

After changing `repos.yaml`, check both scripts in dry-run mode:

```powershell
powershell -File scripts/bootstrap.ps1 -Layers 01-visual-office -DryRun
bash scripts/bootstrap.sh --layers 01-visual-office --dry-run
```

Optional runtimes are skipped unless `-IncludeOptional` or `--include-optional` is passed. Both scripts clone into `vendor/` by default.

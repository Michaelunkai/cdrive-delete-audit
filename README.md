# CDrive Delete Audit

Read-only Windows PowerShell tool for ranking high-confidence C: drive delete candidates.

The audit uses the Everything command-line client (`bin\es.exe`) to query indexed files quickly, applies conservative allow/deny rules, and writes per-run CSV, JSON, text report, and an exact force-delete one-liner. Normal audit mode does not delete files.

## Contents

- `Invoke-CDriveDeleteAudit.ps1` - main audit script copied from `C:\ProgramData\Hermes\CDriveDeleteAudit`.
- `bin\es.exe` - Everything CLI used by the script.
- `bin\es.zip` - copied upstream ES CLI archive.
- `Invoke-CDriveDeleteAudit.ps1.bak_20260603_173943` - original source backup preserved for comparison.
- `tests\Test-CDriveDeleteAudit.ps1` - syntax and non-destructive smoke verification.

## Usage

Run a read-only audit:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Invoke-CDriveDeleteAudit.ps1
```

Limit output and write reports to a chosen folder:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Invoke-CDriveDeleteAudit.ps1 -Top 10 -OutputRoot C:\Temp\CDriveDeleteAudit
```

Open the report folder after the read-only audit:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Invoke-CDriveDeleteAudit.ps1 -Top 10 -OpenReportFolder
```

Delete mode is intentionally separate and requires an explicit manifest:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Invoke-CDriveDeleteAudit.ps1 -ForceDeleteListed -DeleteManifest C:\Temp\CDriveDeleteAudit\<run>\top-delete-candidates.csv
```

## Safety Notes

Normal mode is read-only. The script excludes Windows system stores, installed application paths, browser identity/profile databases, personal folders, Python/Docker/container state, Hermes/Codex state, and ambiguous app state. Delete mode only acts on paths from the provided CSV manifest.

## Verification

Run the packaged verification script:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-CDriveDeleteAudit.ps1
```

The verification checks PowerShell parsing, confirms bundled ES assets exist, then runs a read-only `-Top 1` audit into a temporary folder.

# Setup: get everything in one place

Do this once, before P00. Run `tools\run.cmd check-env` afterwards; it checks what it can.

## Tools
- Windows 11 with **Developer Mode on** (Settings, System, For developers).
- Visual Studio 2022 or newer with workloads: **.NET desktop development** and **Windows application development / WinUI**. (Windows App SDK C# templates.)
- .NET SDK 8 or newer (`dotnet --list-sdks`).
- Git and the GitHub CLI, signed in (`gh auth login`).
- Optional: check Microsoft Learn for the current widget debugging tools (the older Dev Home widget tooling may have been retired).

## Accounts and keys
| Item | Why | How |
|---|---|---|
| Google Cloud project | Calendar access | Create a project, enable the Google Calendar API, create an OAuth client of type "Desktop app", add yourself as a test user. Keep the client ID out of the repo. |
| GitHub token | GitHub streak widget | Fine-grained personal access token with read-only access to your public profile and contribution data. Stored in the Windows credential vault by the app, never in files. |
| Test calendar data | Realistic calendar testing | A Google account (yours or a test one) with a few upcoming and recurring events. |
| Code-signing certificate | Sideloading the MSIX | Create a self-signed certificate for development (see below). |

## Self-signed certificate (development only)
Run in an elevated PowerShell:
```
$cert = New-SelfSignedCertificate -Type Custom -Subject "CN=Glance Dev" -KeyUsage DigitalSignature -FriendlyName "Glance Dev" -CertStoreLocation "Cert:\CurrentUser\My" -TextExtension @("2.5.29.37={text}1.3.6.1.5.5.7.3.3", "2.5.29.19={text}")
```
Then export it and trust it for sideloading (Trusted People store) as described in Microsoft's MSIX signing documentation. The certificate subject must match the package publisher in `Package.appxmanifest`.

## Local configuration
Create `src/Glance.App/appsettings.user.json` (git-ignored) or use `dotnet user-secrets` for:
- `Google:ClientId`
- `Google:ClientSecret` (desktop clients still issue one; treat it as non-confidential but keep it out of git)
No other keys are needed for functional phases.

## Hardware notes
- Battery work needs a laptop. The collector must degrade gracefully on desktops (no battery).
- Some laptops do not report cycle count. That is expected, not a bug.

## Where things live
- Code: this repository.
- Agent instructions: `AGENTS.md`, `docs/agent/`.
- Progress: `docs/agent/STATE.md` and `docs/agent/reports/`.
- Experiment scores: `..\glance-fitness-log.csv` (a sibling of your repo folders, created by the scoring script).

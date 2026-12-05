# P08: Integration (connect the dots)

## Role
You are the integrator. Your job is to make every piece work together, find the seams that leak, and prove the whole system works.

## Load first
AGENTS.md, STATE.md, every report from P01 to P07, docs/PRD.md sections 4, 5.3, 5.5, 5.8, 5.10, docs/agent/E2E-CHECKLIST.md.

## Objective
All widgets, collectors, settings and actions run together from one composition root, with the remaining features (system health, GitHub streak, Today card, weekly recap) added, and a diagnostics page that shows the health of the whole system.

## Non-goals
Design polish. New features beyond the PRD.

## Inputs
Everything built so far. The owner's GitHub token (stored by the app in the credential vault).

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P08` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Build:
- A single composition root (dependency injection) used by the tray app and the provider mode, with one place for configuration.
- System health sampler (CPU, RAM, disk, network throughput; temperature only if a supported source exists, otherwise hidden) with sparklines.
- GitHub streak: contribution streak, commits today, weekly total via the GitHub GraphQL API with the token; offline cache; privacy-aware.
- Today card combining next event, top task, habit rings and streak, with section toggles and ordering in settings.
- Weekly recap computed from stored data (study minutes, water completion, sessions done, cancelled and missed, battery stats, tasks completed), visible in the app and as a compact widget.
- Layout settings: combined card, separate widgets, or both; per-widget privacy mode overrides the global one.
- **Diagnostics page** in the app: each collector's last success time and last error, last widget update per widget, database size, bridge status, app and package version, and a button that copies a redacted log bundle.
- A script `tools/smoke.ps1` that checks the database, the bridge folder, and recent collector heartbeats and prints a pass or fail table.

## Acceptance tests
1. Cold start, warm start, and start after sleep all reach a healthy diagnostics page within 30 seconds.
2. Every item in docs/agent/E2E-CHECKLIST.md is executed; each is ticked, failed with an issue, or marked unverified with a reason. Do not tick items you did not run.
3. Cross-component tests: a study session, a water log and a calendar change each appear in the Today card and weekly recap correctly.
4. Disabling one integration (calendar off, GitHub offline, bridge missing) degrades only that widget; all others continue.
5. Privacy modes verified on every widget including Today and recap.

## Verify
`dotnet test`, `tools/smoke.ps1`, and the E2E checklist on the owner's laptop. Ask the owner to run the manual items you cannot run.

## Stop and ask when
Integration reveals that an earlier phase's design cannot support a requirement. Describe the conflict and propose a fix instead of patching around it.

## Report
Use the report format in AGENTS.md, with the completed E2E checklist attached.

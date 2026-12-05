# AGENTS.md: Glance

Read this file first in every session. It is the contract between you (the coding agent) and the project owner.

## What Glance is
Ad-free lock screen widgets for Windows 11, plus a companion app. Widgets: Battery+, habit rings (water, study, exercise), consistency graph, Google Calendar (read-only), built-in tasks, system health, Today card, weekly recap. Local-only data. MIT license. Status: pre-code. The full spec is `docs/PRD.md`.

## Order of authority
1. This file
2. `docs/PRD.md`
3. The phase prompt in `docs/agent/prompts/`
4. `docs/agent/STATE.md` (current phase, decisions, open questions)

If two sources disagree, stop and note it in your report. Do not silently pick one. If Microsoft's current documentation disagrees with this repo about an API, the documentation wins; record the difference in your report.

## Locked decisions
- C#, .NET 8 or later, WinUI 3, Windows App SDK, packaged as MSIX, sideloaded (no Store).
- One packaged app exe that runs either as the tray companion or as the widget provider COM server. Confirm the current pattern in Microsoft's widget provider docs and sample.
- SQLite in WAL mode shared by the companion app and the widget provider.
- SkiaSharp for rendering rings, sparklines and graphs to images (verify in the spike that widgets can display them).
- Tasks are built in (no Google Tasks). Calendar is read-only with a bring-your-own Google client ID.
- No telemetry, no Glance account, no network calls except the integrations the user connects.

## Repository layout (create as phases require)
```
src/Glance.Core          pure logic, no Windows dependencies, heavily unit-tested
src/Glance.Data          SQLite schema, migrations, repositories
src/Glance.Collectors    battery, system, GitHub, study bridge reader, calendar
src/Glance.Rendering     Skia image rendering, card view-models
src/Glance.App           WinUI 3 app: tray, settings, widget provider mode
tests/                   one test project per src project
spikes/                  throwaway experiments (never imported by src)
tools/                   scripts for environment checks and scoring
docs/                    PRD, agent kit, bridge schema, reports
```

## Rules of engagement
1. **Function first.** Until the owner declares gate G1 passed, UI is plain and functional. No visual polish, no custom styling beyond what is needed to operate the feature. Design happens in phase P10.
2. **Logic before UI.** Put every rule (targets, streaks, privacy redaction, schedules) in `Glance.Core` with tests before wiring it to anything Windows-specific.
3. **Never invent APIs.** If you are not sure an API, manifest key or NuGet package exists, look it up in current documentation or build a tiny spike to prove it. Record the result in the report.
4. **Small steps.** Plan in at most 10 lines, then work in small commits with conventional messages (`feat:`, `fix:`, `test:`, `docs:`, `chore:`). Each commit builds.
5. **No scope creep.** Do only what the phase prompt asks. Put good ideas in the report under "Suggestions".
6. **No placeholders.** No TODO stubs that pretend to work, no lorem ipsum, no fake data in shipped code. Fixtures live in `tests/`.
7. **Secrets** never enter the repo. Use user-secrets, environment variables or the Windows credential vault. Commit `.env.example` style files only.
8. **Honest reporting.** State exactly what you ran and what you could not run. Windows-specific behavior you cannot execute in your environment must be listed as "unverified" with manual test steps. Never claim to have seen something you did not run.
9. **Time is hard.** Use an injectable clock. Handle time zones, DST and week boundaries in tests. Weeks start on Monday by default.
10. **Privacy is a feature.** Redaction happens in the view-model layer and is covered by tests; widgets must never receive text that the current privacy mode forbids.

## Session protocol
1. Read this file, `docs/agent/STATE.md`, the relevant PRD sections and the phase prompt.
2. Write your plan (10 lines max) at the top of your working notes.
3. Implement, verifying as you go.
4. Run `tools/run.cmd score-run -Phase <ID>` and fix anything it flags.
5. Write `docs/agent/reports/<ID>.md` using the report format below.
6. Update `docs/agent/STATE.md`.
7. Stop. Do not start the next phase.

## Report format
```
# <ID> report
Status: done | partial | blocked
What changed: (bullets, files)
Acceptance tests: (each criterion, pass/fail, evidence)
Ran: (commands and results)
Could not run / unverified: (with manual steps)
Decisions made: (and why)
Surprises: (docs vs reality, API gaps)
Suggestions: (out of scope ideas)
Next phase needs from the owner: (keys, screenshots, decisions)
```

## Definition of done (every phase)
Acceptance criteria in the phase prompt are met or explicitly listed as unmet; build and tests pass; no secrets or placeholders; report written; STATE updated; commits made.

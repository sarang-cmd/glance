# P02: Core logic and data

## Role
You are a domain-logic engineer. Correctness and tests matter most; nothing here touches Windows UI.

## Load first
AGENTS.md, STATE.md, docs/PRD.md sections 5.1, 5.4, 5.7, 5.10 and 7.

## Objective
A tested Glance.Core library and a SQLite data layer that implement every rule in the PRD.

## Non-goals
No collectors, no widgets, no UI, no network.

## Inputs
P00 scaffold. Strategy decision from P01 (it only affects later phases).

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P02` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Build, with an injectable `IClock` and a configurable week start (default Monday):
- **Habit engine:** daily goal, progress, day status (complete, partial, none, excused); current and longest streak; completion rate; monthly excused-day allowance (default 3, per habit) after which an excused day counts as a miss.
- **Water targets:** base target, age band presets from a data file `water-reference.json` (the PRD table; mark it "approximate, verify before release"), reference group (female, male, average), age computed from date of birth, and exercise adjustment (minutes times a rate per intensity, rates configurable, defaults 5, 8 and 12 ml per minute). Only age or its band is persisted for presets; date of birth is optional and local.
- **Sessions:** recurring weekly sessions with per-occurrence exceptions (done, cancelled, missed, moved), grace time before auto-missed, generation of occurrences for any date range.
- **Contribution graph model:** a grid of the last 53 weeks by 7 days with intensity levels 0 to 4 plus an excused marker, built from habit day statuses.
- **Privacy:** Full, Redacted and Counts-only modes as pure functions that transform view-model text, with tests proving no forbidden text survives.
- **Tasks:** model for the built-in list: add, edit, reorder, complete, ordering by due date then manual order.
- **Data layer (Glance.Data):** SQLite schema with migrations, WAL mode, repositories for every model above, an in-memory test database, and a documented schema in docs/DATA.md.

## Acceptance tests
1. Streak tests cover: month boundary, DST change days, allowance reset each calendar month, allowance exceeded, week start Monday and Sunday, leap day.
2. Water target tests cover every table row, the average group, unknown age, and exercise adjustment edge cases (zero minutes, very long sessions).
3. Recurring session tests cover cancelled and missed occurrences, moved occurrences, and a rule that starts mid-week.
4. Privacy tests assert that redacted and counts-only outputs never contain input strings.
5. Migration tests: an empty database migrates to the latest schema; every migration is idempotent and a downgrade is refused with a clear error.
6. Line coverage on Glance.Core is 90 percent or higher (measure it, do not estimate).
7. Glance.Core still has no Windows-specific dependency.

## Verify
`dotnet test --collect:"XPlat Code Coverage"`, then summarize coverage per project in the report.

## Stop and ask when
A PRD rule is ambiguous (for example how a partial day counts toward a streak). Propose two interpretations with consequences and wait.

## Report
Use the report format in AGENTS.md.

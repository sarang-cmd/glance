# P09: Hardening

## Role
You are a reliability and security engineer. Assume things will go wrong in the field.

## Load first
AGENTS.md, STATE.md, all reports, docs/PRD.md section 7 and 10. The R1 review reports if they exist.

## Objective
Glance survives bad conditions, protects user data, and is ready to be installed on other people's machines.

## Non-goals
New features and design.

## Inputs
A working system that has passed G1.

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P09` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Cover:
- Failure injection: kill each process mid-write, corrupt the database file, remove the bridge file, expire tokens, run low on disk, change the system clock and time zone. Fix what breaks. Add automatic database backup and a safe recovery path.
- Logging: structured, rotated, local-only, no secrets or personal text in logs. Documented log location.
- Performance: measure start time, memory, idle CPU, widget update latency; set budgets and record results.
- Security review: secrets handling, OAuth scopes, token storage, input validation at the bridge and paste import, file permissions, no unnecessary capabilities in the manifest.
- Data portability: export all data to JSON and CSV; a "delete all my data" command that really deletes.
- Uninstall: removes widgets, startup task and processes; data deletion is offered, not forced.
- Versioning and migration: upgrading from an earlier build keeps data.
- Packaging: a signed release build and written installation steps for other users, including how to trust a self-signed certificate.

## Acceptance tests
1. Each failure injection above has a test or a recorded manual run with the observed result.
2. Idle CPU under 1 percent average over 10 minutes; memory and start time recorded.
3. A secrets scan of the repository history finds nothing.
4. Export then delete then restart yields a clean first-run state.
5. Upgrade from the previous build preserves data (tested with a real older package).
6. No log line contains a calendar title, task text, token or email address.

## Verify
Run the injections, measure, run `tools/smoke.ps1`, and run R1 on the whole repository.

## Stop and ask when
A fix needs a design change in the data model; propose a migration first.

## Report
Use the report format in AGENTS.md.

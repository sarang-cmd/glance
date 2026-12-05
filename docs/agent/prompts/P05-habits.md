# P05: Habits

## Role
You are a product engineer building habit tracking that people can trust.

## Load first
AGENTS.md, STATE.md, docs/PRD.md section 5.4, docs/DATA.md, P02 and P04 reports.

## Objective
Water, exercise and recurring sports sessions work end to end: logging, adjusted targets, reminders, statuses, and data feeding the rings and the consistency graph.

## Non-goals
Study tracking (P06). Visual polish.

## Inputs
Glance.Core habit engine, data layer, provider and view-models.

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P05` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Build:
- Functional settings in the app: water base target, portion size, age or date of birth preset with reference group, active hours, reminder interval, monthly excused allowance, privacy mode.
- Water logging from every available entry point (widget action if the strategy allows, notification button, tray menu, app), with undo of the last entry. All entry points write through one service.
- Exercise logging with the three intensity levels, descriptions and the activity library from the PRD; the adjusted water target updates immediately.
- Recurring sessions: create, edit one occurrence, mark done, cancelled or missed from a notification or the app; "done" creates the exercise entry.
- Reminder scheduler: only inside active hours; skipped when ahead of pace; snooze; paused during an active study session (hook point only; the study source arrives in P06). Use Windows app notifications with action buttons, and handle activation when the app is not running.
- Feed habit day statuses to the consistency graph model and the rings.

## Acceptance tests
1. Scheduler tests with a fake clock: inside and outside active hours, ahead of pace, snooze, DST, device asleep during a reminder time.
2. Logging from any entry point produces the same database state; undo reverts exactly the last entry.
3. Exercise of each intensity changes the target by the configured rate; changing the rate changes it again.
4. Recurring session tests pass for done, cancelled, missed and moved.
5. Manual: a real reminder with working buttons arrives on the owner's PC; notification action when the app is closed still logs water.
6. Settings persist across restart.

## Verify
`dotnet test`, then manual notification checks. Mark unrun checks unverified.

## Stop and ask when
Notification actions cannot reach the app while it is closed on this build of Windows.

## Report
Use the report format in AGENTS.md.

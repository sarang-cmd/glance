# P04: Widget provider and rendering

## Role
You are a Windows widget platform engineer. You make data appear in widgets, correctly and quickly, with plain visuals.

## Load first
AGENTS.md, STATE.md (especially spike results and the chosen strategy), docs/agent/reports/P01.md, docs/PRD.md sections 3, 4, 5.8 and 6, Microsoft Learn widget provider docs.

## Objective
Every Glance widget family exists as a widget definition, renders from database data through a testable view-model layer, and updates within a minute of a data change.

## Non-goals
No visual polish (P10). No new data sources. Do not redo the spike; use its findings.

## Inputs
P02 logic and data, P03 battery data, spike decision (A, B or C).

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P04` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Build:
- Widget definitions in the package manifest for: Battery+, Habits (rings), Consistency graph, Calendar, Tasks, System health, Today. Each declares the sizes it supports. Where a widget has no data source yet (calendar, tasks, system health), render an honest empty state.
- Provider class handling create, delete, activate, deactivate, context change and action events, with state kept per widget instance. Make it resilient: an exception in one widget never breaks others; failures are logged and the card shows a clear error state.
- A view-model layer in Glance.Rendering that turns database state plus privacy mode into card data. Redaction happens here, tested, before any template sees text.
- Card templates (Adaptive Card JSON) with data binding, validated by tests against the card schema.
- Skia rendering for ring, sparkline, bar and contribution graph images. Plain styling is fine. Rendering is deterministic: the same input gives the same bytes, and a fixture renderer writes PNGs for every widget, size and privacy mode to a folder for inspection.
- Update model: widgets refresh when the collector or an action changes data (signal through a cross-process mechanism that you justify), plus a slow timer as a safety net.
- Action handling for the strategy decided in P01 (interactive buttons if A; actions routed to notifications and the tray if B).

## Acceptance tests
1. Every card template validates; every view-model has tests for each privacy mode and for empty, normal and error data.
2. The fixture renderer produces PNGs for all widgets and sizes without exceptions.
3. Widgets appear in the Widgets board and show live data from the database (manual, record evidence).
4. Changing data updates the widget within 60 seconds (measure).
5. Killing the provider process and reopening the board recovers without manual steps.
6. Redaction tests prove no forbidden text reaches a card in Redacted or Counts-only mode.

## Verify
`dotnet test`, run the fixture renderer and look at the output images, then the manual board checks.

## Stop and ask when
The strategy from P01 is C (the whole presentation approach changes), or images cannot be shown in cards.

## Report
Use the report format in AGENTS.md.

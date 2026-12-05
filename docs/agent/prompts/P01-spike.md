# P01: Lock screen spike

## Role
You are a platform engineer finding out, with evidence, what Windows 11 actually allows on the lock screen. Facts matter more than code here.

## Load first
AGENTS.md, STATE.md, docs/PRD.md sections 3, 8 and 10, docs/bridge/SCHEMA.md, Microsoft Learn pages on widget providers (Windows App SDK) and Adaptive Cards for widgets.

## Objective
A short evidence-based report that decides how Glance shows information on the lock screen, plus a minimal spike widget the owner can test by hand.

## Non-goals
No production code in src/. No design. Do not build real widgets.

## Inputs
The owner's PC is Windows 11 Home, version 26H2, build 26300.x, a laptop. The owner can perform lock screen checks and report results.

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P01` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Build one spike widget in `spikes/LockSpike` (packaged, with a widget provider) that shows a counter, a text field of the current time, and one button that increments the counter. Then write `docs/agent/spike-manual-steps.md`: a numbered list the owner follows on the real machine, with a results table to fill in. Stop after writing it and ask the owner to run it. Resume only when the owner supplies results.

Questions the spike must answer (record evidence for each):
1. Does the widget appear in the Widgets board? Can it be added to the lock screen?
2. While the PC is locked, does the button work, do nothing, or demand unlock?
3. Can the provider push updates (WidgetManager update) and how fast do they show?
4. Can a card display an image: data URI, or a file under the app's local data folder? Maximum practical size?
5. Can the tray app and the provider process read and write the same SQLite file (WAL) safely?
6. MSIX file system virtualization: if an unpackaged app writes to the bridge folder candidates in docs/bridge/SCHEMA.md, does the packaged reader see it? Pick the working path.
7. Do toast notifications with action buttons work on the lock screen?
8. Does a startup task in the manifest start the tray app at login?
9. What happens after sleep and resume, sign-out and sign-in, and a provider crash?

## Acceptance tests
1. The spike builds, installs and appears as a widget.
2. docs/agent/spike-manual-steps.md exists with exact steps and a results table.
3. After the owner reports results, docs/agent/reports/P01.md answers all nine questions with evidence or marks them "unverified".
4. The report ends with a decision:
   - **Strategy A:** widgets pin to the lock screen and buttons work: build interactive widgets.
   - **Strategy B:** widgets pin but buttons are inert while locked: read-only lock widgets, with actions through notification buttons and the tray.
   - **Strategy C:** widgets cannot be pinned: fall back to Glance rendering a lock screen image (verify the lock screen image API for packaged apps) plus the Widgets board and tray.
5. STATE.md "Spike results" section is filled in.

## Verify
Build and install the spike. The owner runs the manual steps. You never claim a lock screen behavior you did not observe or receive from the owner.

## Stop and ask when
The owner has not provided results (this is expected: stop after step 2 of the tasks above), or Microsoft documentation contradicts what the spike shows.

## Report
Use the report format in AGENTS.md, plus the decision.

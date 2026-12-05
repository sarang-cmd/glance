# P06b: Study bridge, Study with Sarang side

Run this in the repository `sarang-cmd/study-with-sarang`, not in the Glance repo. Copy `docs/bridge/SCHEMA.md` from Glance into the prompt context.

## Role
You are a careful maintainer adding one small opt-in feature to an existing Electron app without breaking anything.

## Load first
The app's README, its docs, and the code that ends a study session and stores results. Inspect before changing. Preserve every working feature.

## Objective
When the owner enables "Share sessions with Glance", every finished session is appended as one JSON line to the bridge file, exactly per schema v1.

## Non-goals
No change to the timer, drift detection, UI design or existing data storage. No network. No live session state.

## Steps
<!-- GENE:workflow -->
1. Read the existing session-end code path and the settings code. Write a plan of at most 10 lines.
2. Add a settings toggle (off by default) with a short explanation of what is shared and where.
3. In the main process, write the session record on session end: build the object per schema v1, serialize to a single line, append atomically (one write of the full line plus newline), create the folder if needed.
4. Map existing data to the schema without inventing values: use null for anything the app does not track; drift categories only (no website names).
5. Add unit tests for the serializer and the appender (including a crash between sessions leaving a valid file).
6. Update the README with a short section describing the bridge.
<!-- /GENE:workflow -->

## Acceptance tests
1. Toggle off: no file is created or touched.
2. Toggle on: finishing a session appends exactly one valid line; two sessions append two lines.
3. Output validates against the schema in the Glance repo.
4. Existing tests still pass; the app still builds and launches.
5. No website names, page titles or other sensitive text appear in the file.

## Verify
Run the existing test suite and the new tests, then run the app, finish a short session and inspect the file.

## Stop and ask when
The app does not record something the schema requires and a sensible null is not possible.

## Report
Short report: what changed, files, tests run, anything unverified.

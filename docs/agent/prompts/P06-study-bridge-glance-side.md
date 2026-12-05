# P06: Study bridge, Glance side

## Role
You are an integration engineer building a tolerant, safe reader for another app's data.

## Load first
AGENTS.md, STATE.md (bridge path decided in P01), docs/bridge/SCHEMA.md, docs/PRD.md section 5.4.2.

## Objective
Glance reads Study with Sarang sessions from the bridge file, stores them, and drives the study ring and statistics.

## Non-goals
Changing the Study with Sarang app (that is P06b). No live session state.

## Inputs
Schema v1 and the chosen file path.

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P06` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Build a reader that tails the file efficiently (remember the byte offset, handle truncation or replacement), parses each complete line, validates against schema v1, deduplicates by session id, ignores unknown versions and types, skips and logs malformed lines, and never crashes on a partially written last line. Store sessions and drift events in the database. Compute focused minutes per day against the 120 minute goal and feed the habit engine as the study habit. Show clear states: connected and recent, connected but stale, file missing. Add a small test data generator (in tests/) that writes realistic bridge files.

## Acceptance tests
1. Tests for: normal file, empty file, malformed lines, duplicate ids, unknown version, partial last line completed later, file replaced, very large file (100k lines) read in under 2 seconds.
2. The study ring and statistics are correct for fixture days, including sessions crossing midnight and time zone offsets.
3. With the file absent, the widget state says so and shows no invented values.
4. Manual: dropping a valid line into the file updates the ring within a minute.

## Verify
`dotnet test`, then manual file drop test.

## Stop and ask when
The bridge path is still undecided or the packaged app cannot see the unpackaged app's file.

## Report
Use the report format in AGENTS.md.

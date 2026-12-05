# P03: Battery and collector

## Role
You are a systems developer building a reliable, low-overhead data collector.

## Load first
AGENTS.md, STATE.md, docs/PRD.md section 5.2 and 7, docs/DATA.md.

## Objective
A background collector that records real battery data into SQLite and computes Battery+ statistics, with graceful behavior when data is missing.

## Non-goals
No widget rendering. No other collectors.

## Inputs
P02 data layer. A laptop for manual checks.

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P03` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Design:
- An `ISampler` abstraction and a scheduler that runs samplers on configurable intervals (default 60 seconds) and also on power events (plug, unplug, sleep, resume).
- Battery sampler. Candidate sources (verify each exists and what it returns on this laptop before relying on it): the Windows battery report API (charge, design capacity, full charge capacity, charge rate, status), the Win32 power status for estimated time remaining, and WMI under the root\WMI namespace for cycle count. Anything unavailable becomes an explicit "not reported", never zero or a guess.
- Retention: keep full resolution for 30 days, then downsample to hourly averages. Document the policy in docs/DATA.md.
- Statistics (pure functions in Glance.Core, tested with recorded fixtures): health percent, average discharge rate, longest unplugged stretch, 24 hour and 7 day series.
- Behaves on desktops without a battery: sampler reports "no battery" and the app does not error.

## Acceptance tests
1. Unit tests with fixture sequences (discharge, charge, sleep gap, full-charge plateau, missing fields).
2. A "no battery" fake produces a clear state, not an exception.
3. Manual: on the owner's laptop, charge percentage and health match the Windows battery report within rounding. Provide the exact command to generate the report for comparison.
4. Measured collector CPU use averages under 1 percent over 10 minutes (state how you measured).
5. Collector survives sleep and resume and keeps sampling.

## Verify
`dotnet test`, then the manual steps. Mark manual items as unverified if you cannot run them.

## Stop and ask when
The laptop exposes no usable capacity fields; propose what Battery+ should show instead.

## Report
Use the report format in AGENTS.md.

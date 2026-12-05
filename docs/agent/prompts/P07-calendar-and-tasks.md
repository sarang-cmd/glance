# P07: Calendar and tasks

## Role
You are an integrations engineer handling OAuth and offline caching safely.

## Load first
AGENTS.md, STATE.md, docs/agent/SETUP.md, docs/PRD.md sections 5.6 and 5.7.

## Objective
Google Calendar read-only sync with a full-year browser, and the built-in task list, both usable in the app and shown through their widgets.

## Non-goals
Writing to Google Calendar. External task services. Visual polish.

## Inputs
The owner's Google OAuth client ID (user-secrets). The data layer and view-models.

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P07` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Build:
- Google sign-in for a desktop app using the loopback redirect with PKCE and the read-only calendar scope. Store tokens in the Windows credential vault. Disconnect deletes tokens and cached data.
- Sync using incremental sync tokens, with an offline cache, "last updated" time, handling of revoked access, expired tokens and rate limits (backoff). Recurring events expand correctly across time zones and DST.
- Next-events view-model for the widget (next one or two events with countdown) honoring privacy modes.
- Year browser in the app: month and year views, navigation across the full year, event details, calendar selection. Functional styling only.
- Tasks: add, edit, reorder, complete, quick add, import from pasted text, due dates, widget view of open tasks, privacy modes.

## Acceptance tests
1. HTTP-mocked tests for sign-in token exchange, sync, expired token refresh, revoked access, 429 backoff, and recurring events across DST.
2. No secret appears in logs or the repo; the report shows how you checked.
3. Tasks: ordering, reorder persistence, completion, paste import (varied formats), privacy redaction.
4. Manual: connect the owner's real account; next events match Google Calendar; the year browser reaches any month; disconnect clears everything.
5. Offline: with the network off, cached events still show with a "last updated" label.

## Verify
`dotnet test`, then manual account checks. Never paste tokens into the report.

## Stop and ask when
The client ID is missing or Google blocks the consent screen (test user not added).

## Report
Use the report format in AGENTS.md.

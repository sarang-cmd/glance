# Glance bridge schema v1 (draft)

Study with Sarang writes; Glance reads. One JSON object per line (JSON Lines, UTF-8, `\n` line endings). The file is append-only.

## Location
Decided in the spike (P01) because MSIX packages can virtualize writes under AppData. Candidates, in order of preference:
1. `%LOCALAPPDATA%\Glance\bridge\sessions.jsonl` (check that the packaged reader sees the real folder)
2. `%USERPROFILE%\Documents\Glance\bridge\sessions.jsonl`

The chosen path is recorded in `docs/agent/STATE.md` and in this file.

## Record: session (written when a session ends)
```json
{
  "v": 1,
  "type": "session",
  "id": "3f1c8a52-...-uuid",
  "startedAt": "2026-11-05T14:02:11+01:00",
  "endedAt": "2026-11-05T15:34:40+01:00",
  "goalMinutes": 90,
  "totalSeconds": 5549,
  "focusedSeconds": 4980,
  "driftEvents": [
    { "at": "2026-11-05T14:41:09+01:00", "durationSeconds": 95, "category": "website" }
  ],
  "subject": "Chemistry",
  "focusRating": 4,
  "app": "study-with-sarang",
  "appVersion": "1.4.0"
}
```

## Rules
- `v` is required. Readers ignore records with an unknown `v` and unknown `type`.
- `id` is unique; readers deduplicate by `id` (a session may be written twice after a crash).
- Timestamps are ISO 8601 with offset.
- `driftEvents[].category` is one of `website`, `app`, `idle`. Do not write website names or titles by default; the owner can opt in to labels later.
- `subject` and `focusRating` are nullable.
- Writers append a complete line in one write and end it with `\n`. Readers ignore a final line without a newline until it is completed.
- Readers must tolerate malformed lines (skip and log).

## Reserved for later
`{"v":1,"type":"active", ...}` for live session state, deferred until needed.

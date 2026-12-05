# Glance build pipeline

Function first, then beauty. Everything is wired and working before any design work starts.

## Stages and gates

```mermaid
flowchart LR
  A[Stage A: Foundation<br/>P00 scaffold, P01 spike] --> B[Stage B: Core logic<br/>P02]
  B --> C[Stage C: Data sources<br/>P03 battery, P05 habits, P06 study, P07 calendar and tasks]
  B --> D[P04 provider and rendering]
  C --> E[Stage D: Connect<br/>P08 integration]
  D --> E
  E --> G1{Gate G1<br/>works end to end}
  G1 --> F[P09 hardening]
  F --> H[Stage E: Design<br/>P10]
  H --> G2{Gate G2<br/>owner approves}
  G2 --> R[P11 release]
```

| ID | Prompt | Output | Needs from you |
|---|---|---|---|
| P00 | Environment and scaffold | Solution builds, test project runs, build notes | Run SETUP.md |
| P01 | Spike | Evidence on what works on the lock screen, decision A, B or C | Manual lock screen checks |
| P02 | Core logic and data | Tested habit engine, schema, privacy redaction | Nothing |
| P03 | Battery and collector | Real battery data in the database | A laptop |
| P04 | Provider and rendering | Every widget renders from data, updates live | Nothing |
| P05 | Habits | Water, exercise, sessions, reminders, graph data | Nothing |
| P06 | Study bridge, Glance side | Reads Study with Sarang sessions | Nothing |
| P06b | Study bridge, Study app side | Study with Sarang writes sessions | Separate repo access |
| P07 | Calendar and tasks | Google Calendar sync, built-in tasks | Google client ID |
| P08 | Integration | Today card, system health, GitHub streak, recap, diagnostics page | GitHub token |
| P09 | Hardening | Reliability, logging, signing, data safety | Nothing |
| P10 | Design | Design system, visual QA loop, beautiful widgets and app | Reference images |
| P11 | Release | Signed build, GitHub release, winget draft | Decisions on name and domain |
| R1 | Independent review | Findings report | Run in a fresh session |

Parallel work is safe after P02: P03, P05, P06 and P06b touch different folders. Use one git worktree per branch (see EVOLVE.md for the helper script).

## The loop for every phase

1. **Load.** New session. The agent reads AGENTS.md, STATE.md, the PRD sections and the phase prompt.
2. **Plan.** Ten lines maximum, written before any code.
3. **Build.** Small commits, tests first for logic.
4. **Verify.** `tools\run.cmd score-run -Phase <ID>` and the phase acceptance tests.
5. **Review.** Open a fresh session and run `R1-review.md` against the diff. Fresh context is the point.
6. **Fix.** The original session addresses blocker and major findings only.
7. **Report and state.** Report file, STATE.md update.
8. **You decide.** Merge, or send it back with the report's open items.

## Gate G1: everything works end to end
You declare G1 passed only after `docs/agent/E2E-CHECKLIST.md` is complete on your own laptop. G1 means ugly but correct: every widget shows real data, every action works, privacy modes work, and the diagnostics page shows healthy collectors.

## Gate G2: design approved
After P10, the agent produces a contact sheet of every widget in every size, theme and privacy mode. You approve it or list changes. P10 repeats until you approve.

## How to start
1. Complete `SETUP.md` and run `tools\run.cmd check-env`.
2. Start a new agent session in the repo folder.
3. Paste: `Follow AGENTS.md. Run phase P00 using docs/agent/prompts/P00-environment-and-scaffold.md.`
4. When it stops, read its report, run the review prompt, then move to P01.

## Which phases deserve prompt evolution
Evolving prompts costs agent runs. Use `EVOLVE.md` only on the high-risk phases: P01, P04, P08 and P10. Run the champion prompt as written for the rest.

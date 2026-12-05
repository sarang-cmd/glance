# Prompt evolution

The phase prompts are the starting population's champions. For the risky phases, you can breed better ones by running controlled variants and keeping what scores best. This is a disciplined A/B method, not magic: it only works if you score honestly.

## Genes
Each phase prompt marks its **workflow gene** between `<!-- GENE:workflow -->` and `<!-- /GENE:workflow -->`. Everything else (objective, constraints, acceptance tests) is fixed so variants are comparable.

| Gene file | Strategy | Best when |
|---|---|---|
| `genes/workflow-W1.md` | Plan, implement in small steps, verify (champion) | Most phases |
| `genes/workflow-W2.md` | Test first: write failing tests from the acceptance criteria, then implement | Logic-heavy phases (P02, P05, P08) |
| `genes/workflow-W3.md` | Spike, then harden: prove the riskiest API first, then build properly | Unknown APIs (P01, P04) |
| `genes/workflow-W4.md` | Build, then adversarial self-review pass, then fix | Anything that must be right the first time |

## Population
For one phase, run 3 variants, each in its own git worktree so they cannot interfere:
- A: champion (W1)
- B: W2 or W3 (pick by the table)
- C: W4

Create them with the helper:
```
tools\run.cmd new-variant -Phase P04 -Variant A -Workflow W1
tools\run.cmd new-variant -Phase P04 -Variant B -Workflow W3
tools\run.cmd new-variant -Phase P04 -Variant C -Workflow W4
```
Each call makes a worktree at `..\glance-P04-<variant>` on branch `exp/P04-<variant>` and writes a ready-to-paste `PROMPT.md` into it. Open one agent session per worktree and paste that file.

## Fitness
After each run, score it:
```
cd ..\glance-P04-B
tools\run.cmd score-run -Phase P04 -Variant B
```
The script computes an automatic score out of 100 and appends it to `..\glance-fitness-log.csv`.

| Component | Points | How |
|---|---|---|
| Build passes | 30 | `dotnet build` |
| Tests | 30 | Share of tests passing, zero tests scores zero |
| Report present | 10 | `docs/agent/reports/<ID>.md` exists |
| No placeholders | 10 | No TODO, FIXME, NotImplementedException, lorem ipsum |
| No secrets | 10 | No key patterns; any hit zeroes the whole score |
| Reasonable diff size | 10 | Penalty above 1500 changed lines |

Then add the **human score** (0 to 100) to the CSV yourself, judging what the script cannot: Does it actually work on your laptop? Is the code readable? Did it stay in scope? Did the report tell the truth? **Weight the human score at 60 percent and the automatic score at 40 percent.** A variant that games the script but fails on your machine must lose.

## Selection, crossover, mutation
1. **Select:** keep the variant with the best combined score as the new champion for this phase. Merge its branch.
2. **Crossover:** if a loser did one thing clearly better (for example its report was more honest, or it caught an API problem early), copy that instruction into the champion's fixed sections or workflow gene.
3. **Mutate:** change one thing at a time in the next round: tighten a constraint that was violated, add an explicit "do not" for a mistake you saw, or reorder steps. Record the change in the log notes.
4. **Stop** after two rounds or when the champion scores 85 or higher combined. Do not over-fit prompts to one run.

## Fitness log columns
`date, phase, variant, workflow, build, tests_passed, tests_failed, changed_lines, auto_score, human_score, combined, notes`

## Independent review as a selection pressure
Run `prompts/R1-review.md` in a fresh session on the best variant before merging. Findings rated blocker or major must be fixed. This catches the failures a score cannot see (hallucinated APIs, privacy leaks, time zone bugs).

## Honest limits
- Three runs is a small sample. Treat a 3 to 5 point difference as noise.
- The automatic score cannot judge whether the widget really appears on your lock screen. Only you can.
- Do not evolve prompts for phases where the champion already works. Spend the effort where the risk is.

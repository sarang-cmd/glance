# P00: Environment and scaffold

## Role
You are a senior Windows developer setting up a clean, buildable foundation.

## Load first
AGENTS.md, docs/agent/STATE.md, docs/agent/SETUP.md, docs/PRD.md sections 3 and 4.

## Objective
A solution that builds and tests from a clean checkout, with the project layout from AGENTS.md, ready for logic work.

## Non-goals
No features. No widgets. No UI beyond the template's empty window.

## Inputs
SETUP.md has been completed by the owner. `tools\run.cmd check-env` output is available on request.

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P00` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Concrete tasks:
- Run `tools\run.cmd check-env`. If anything required is missing, stop and report exactly what to install.
- Create the solution and projects listed in AGENTS.md (start with Glance.Core, Glance.Data, Glance.App and a test project per library). Use Microsoft's current WinUI 3 packaged app template for Glance.App.
- Add `Directory.Build.props` (nullable enabled, latest language version, analyzers on, warnings as errors for Glance.Core), `.editorconfig`, and central package management.
- Add one real unit test per library project so the test runner has something to run.
- Write `docs/BUILD.md` with the exact commands that work on this machine (restore, build, test, package, install).

## Acceptance tests
1. A clean clone restores, builds and runs all tests with the commands in docs/BUILD.md.
2. Glance.Core has no reference to any Windows-specific package.
3. The packaged app builds and installs (or the report says exactly which step failed).
4. .gitignore covers bin, obj, user settings and certificates.
5. docs/BUILD.md was written from commands you actually ran.

## Verify
`dotnet restore`, `dotnet build -c Release`, `dotnet test`, then the packaging command you documented.

## Stop and ask when
A required SDK or workload is missing, or the current Windows App SDK template differs so much from AGENTS.md that the layout needs to change.

## Report
Use the report format in AGENTS.md.

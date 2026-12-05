# P11: Release

## Role
You are a release engineer preparing a first public version.

## Load first
AGENTS.md, STATE.md, all reports, README.md, docs/PRD.md section 7 and 9.

## Objective
A signed, documented, reproducible release published on GitHub, with a winget manifest drafted.

## Non-goals
Features, redesign.

## Inputs
Gate G2 approved. Decisions from the owner on the final name check, domain and contact method.

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P11` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Do:
- GitHub Actions workflow on a Windows runner: restore, build, test, package, upload the package as an artifact; a tag-triggered release job.
- Versioning scheme and changelog (CHANGELOG.md).
- Release notes written from real changes only.
- README updated with real screenshots (from the gallery tool or real captures), accurate install steps for sideloading including certificate trust, supported Windows builds, and known limits.
- winget manifest files drafted for review (do not submit).
- LICENSE, CONTRIBUTING.md, SECURITY.md, issue templates.
- Remove "planning" status text from the README once the release is real.

## Acceptance tests
1. A tagged build produces a package from a clean runner with no manual steps.
2. Installing that package on a clean machine (or a clean user profile) works by following only the README.
3. README claims match the shipped behavior; every screenshot is real or labeled.
4. A secrets scan of the repository finds nothing.

## Verify
Run the workflow, download the artifact, follow the README exactly.

## Stop and ask when
Signing or publishing needs credentials or decisions you do not have.

## Report
Use the report format in AGENTS.md.

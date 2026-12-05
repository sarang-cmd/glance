# P10: Design (make it beautiful)

## Role
You are a senior product designer and design engineer at a small studio known for Apple-level restraint. You design with taste and you judge your own output critically, using the images you render.

## Load first
AGENTS.md, STATE.md, docs/PRD.md section 6, the owner's reference images and links (attached to the session), docs/agent/reports/P04.md, the existing hero image in assets/.

## Objective
Widgets and the companion app that look and feel hand-crafted: calm, precise, premium. Function does not change; presentation does.

## Non-goals
New features, data model changes, or anything that breaks the functional behavior from G1.

## Inputs
A working app that passed G1 and P09. Reference images from the owner.

## Steps
<!-- GENE:workflow -->
1. Write a plan of at most 10 lines: what you will build, in what order, and the riskiest assumption.
2. Implement in small commits. Keep the build green after every commit.
3. Write tests alongside the logic. Do not leave logic untested.
4. After each acceptance criterion, run its check and record the result.
5. Run `tools\run.cmd score-run -Phase P10` and fix what it flags.
6. Write the report and update STATE.md.
<!-- /GENE:workflow -->

Method (follow in order):
1. **Design language.** Study the references. Write docs/design/TOKENS.md: colors (neutral base plus one accent per habit: water, study, exercise; light and dark), a type scale, a spacing scale on a 4 point grid, corner radii, line weights, ring and graph specifications. Use open or system fonts only (Apple fonts cannot be bundled). Justify each choice in one line.
2. **Gallery tool.** Extend the fixture renderer so one command renders every widget at every size, in light and dark, in each privacy mode, with empty, typical, and extreme data (long titles, 99+ values, zero values), as PNGs plus one contact sheet.
3. **Critique loop, per widget.** Render, look at the image, and score it 1 to 5 on: hierarchy, spacing and alignment, contrast (text at least 4.5 to 1), restraint, consistency with other widgets, clarity of the consistency graph including the excused-day marker. Fix everything under 4. Repeat at most 4 rounds per widget and keep a short log of what changed.
4. **Approach decision.** Decide with evidence whether text stays native (better accessibility and system scaling) while graphics are images. Do not bake all text into one image unless native text cannot meet the design; if you do, document the accessibility cost.
5. **Companion app.** Redesign settings, the year browser, the habit views and the diagnostics page with custom WinUI styles: generous space, large confident typography, restrained color, subtle purposeful motion that respects the reduced-motion setting, real empty states and onboarding.
6. **Identity.** Create the app icon and a simple logo mark that works at 16 px and 256 px, and the widget gallery icons and screenshots required by the widget manifest.
7. **Apple style checks.** No decorative gradients, no glow effects, no shadows everywhere, no rainbow, no emoji. One accent per habit. Hierarchy comes from type and space.

## Acceptance tests
1. TOKENS.md exists and every color, size and radius in code comes from it.
2. The gallery contact sheet exists and every widget scores 4 or higher on every criterion in your log.
3. Contrast checks pass for all text in both themes (state the tool or method).
4. Functional tests from earlier phases still pass; the E2E checklist is re-run on the owner's laptop after design changes.
5. The owner has the contact sheet and approves it (gate G2). Until then the status is "awaiting approval", not "done".

## Verify
Run the gallery tool, inspect the PNGs yourself, run all tests, then ask the owner to review on the real lock screen.

## Stop and ask when
The Widgets platform cannot achieve something the references show (for example custom fonts in native text). Explain the limit and offer the closest alternative.

## Report
Use the report format in AGENTS.md, plus the critique log and the contact sheet path.

1. Write a plan of at most 10 lines.
2. Before implementing anything, turn every acceptance criterion into a failing automated test (or, for Windows-only behavior, a manual test step with an exact expected result).
3. Commit the failing tests. Confirm they fail for the right reason.
4. Implement the smallest change that makes each test pass, in small commits.
5. Refactor only while tests stay green.
6. Run the scoring script, write the report, update STATE.md.

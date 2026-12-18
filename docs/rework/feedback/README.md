# QA Feedback

`visual-qa` writes one immutable Markdown file per QA round here, named `feedback-NNN-<slug>.md` (e.g. `feedback-001-main-menu.md`), using the template in `../RUBRIC.md`.

- Never overwrite a previous feedback file; a re-test is a new number that references the previous one.
- Every finding needs screen/state, expected vs actual, rule reference and screenshot path under `../screenshots/iteration-NN/`.
- No PASS without fresh emulator evidence and all gates checked.

# Review rules

## Important (blocks merge)

- A question ID in `src/data/checklist.json` renumbered, reused or removed. Saved answers and notes are keyed by
  ID, so existing users would see answers on the wrong question.
- A change to the saved-data shape or the storage key in `src/hooks/useChecklist.ts` without a migration of
  existing cases.
- A law reference in question text that no longer resolves in `src/data/generated/html_content_parsed.json`, or
  a hand edit to that generated file instead of a change to `scripts/law_parser.py` and a regeneration.
- Article text that does not match the law it claims to quote (wrong article, truncated paragraph).
- Data leaving the device: a network call, analytics, crash reporting with case content, or logging answers and
  notes. The privacy policy in `docs/` promises local-only storage.
- Personal details, credentials, store or signing keys, or real case content anywhere in this public repo.

Every behavior claim needs a file and line, and a short reason it breaks for a lawyer using the app.

## Nit

Style and naming are a Nit. Report five of those at most.

## Skip

`package-lock.json`, `src/data/generated/`, screenshots and images, store metadata in `project-docs/`, and
anything `scripts/check.sh` already checks (lint, checklist data integrity).

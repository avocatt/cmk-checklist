---
name: verify
description: Prove a change to the checklist app works, not only that it lints. Use before calling a change done, or when asked to verify, check or demo one.
---

# Verify a change

Run from the repo root of a fresh clone. Steps 1-2 need no screen.

1. Install and static gate: `bash scripts/check.sh` (runs `npm ci` the first time). It must end with
   `check.sh: all checks passed`.
2. For a data change (`src/data/checklist.json` or the generated references), the check above already validates
   IDs, types, categories and reference keys. Also print the changed questions and the text each reference
   resolves to, e.g. `node -e "const r=require('./src/data/generated/html_content_parsed.json'); console.log(r['CMK 119/1'].content.slice(0,200))"`.
3. Running app: `npx expo start --web --port 8081`, then open `http://localhost:8081/` in a browser. Create a case,
   answer the changed question, reload the page, and confirm the answer is still there. Tap a law reference
   and confirm the modal shows the article text. Capture screenshots.
   Until the Expo/React Native versions are fixed (see CLAUDE.md), this bundle fails on `@expo/vector-icons`;
   report that instead of working around it.
4. Try something that should fail or be refused: an empty case name, or a reference to an article that is not in
   the generated file (it should fall back to the law's name, not crash). Show what happened.

Report what you ran, the outputs and the screenshots. If a step could not run, say which one and why. Never run
`npm run build:*` or `npm run submit:ios`; those use store credentials and publish.

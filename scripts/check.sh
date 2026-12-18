#!/usr/bin/env bash
# Local gate: lint, checklist data integrity, and byte-compiling the law scripts.
# `npm run typecheck` and `npm test` are not run here yet: both fail on main since
# the expo 53 -> 56 bump (see CLAUDE.md). Add them back once that is fixed.
# Runs from a fresh clone. Exits non-zero if any check fails.
set -u
cd "$(dirname "$0")/.."

[ -d node_modules ] || npm ci --no-audit --no-fund || exit 1

failed=()
run() {
  local name="$1"; shift
  echo "==> $name"
  if ! "$@"; then failed+=("$name"); fi
}

# Saved answers are keyed by question ID, and legal references are looked up by
# "<LAW> <article>" in the generated file, so both must stay consistent.
checklist_data() {
  node - <<'JS'
const checklist = require('./src/data/checklist.json');
const refs = require('./src/data/generated/html_content_parsed.json');
// References that already fall back to the law's name; a new one must resolve.
const KNOWN_UNRESOLVED = new Set(['PVSK 6']);
const refPattern = /(TCK|PVSK|CMK)(?:\s*(?:(?:EK\s+)?(?:m\.?|madde)|EK)?\s*)(\d+(?:[/.]\d+)*)/gi;
const errors = [], seen = new Set();
let questions = 0;
for (const phase of checklist) for (const sub of phase.subCategories) for (const q of sub.items) {
  questions++;
  if (seen.has(q.id)) errors.push(`duplicate question id ${q.id}`);
  seen.add(q.id);
  if (!['yesNo', 'text'].includes(q.type)) errors.push(`${q.id}: unknown type ${q.type}`);
  if (q.category !== sub.name) errors.push(`${q.id}: category "${q.category}" is not its subcategory "${sub.name}"`);
  for (const m of q.question.matchAll(refPattern)) {
    const key = `${m[1].toUpperCase()} ${m[2]}`;
    if (!refs[key] && !KNOWN_UNRESOLVED.has(key)) errors.push(`${q.id}: no legal reference text for "${key}"`);
  }
}
errors.forEach(e => console.error(e));
console.log(`${questions} questions, ${errors.length} problem(s)`);
process.exit(errors.length ? 1 : 0);
JS
}

compile_scripts() { "${PYTHON:-python3}" -m py_compile scripts/*.py; }

run "lint"            npm run -s lint
run "checklist data"  checklist_data
run "python scripts"  compile_scripts

echo
if [ ${#failed[@]} -eq 0 ]; then
  echo "check.sh: all checks passed"
  exit 0
fi
echo "check.sh: FAILED: ${failed[*]}"
exit 1

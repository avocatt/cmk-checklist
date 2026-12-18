#!/usr/bin/env bash
# Stop hook (cloud sessions): the agent may finish only when scripts/check.sh passes.
# Exit 0 = passed; exit 2 = failed, stderr goes back to the agent so it keeps working.
# Exit 1 would mark the hook as broken and let the agent stop, so every failure maps to 2.
# After three failed tries in a row it lets the agent stop and says so; rerun the
# checks yourself before merging in that case.
cd "$CLAUDE_PROJECT_DIR" || exit 2

# Cloud sessions only: locally, run `bash scripts/check.sh` yourself (the verify skill does).
[ "$CLAUDE_CODE_REMOTE" = "true" ] || exit 0

# Skip when the branch has no changes, or when the tree is exactly the one that last passed.
base=$(git merge-base HEAD origin/main 2>/dev/null || git rev-parse HEAD)
if git diff --quiet "$base" && [ -z "$(git status --porcelain --untracked-files=normal)" ]; then
  exit 0
fi
key=$(echo "$CLAUDE_PROJECT_DIR" | cksum | cut -d' ' -f1)
tries_file="${TMPDIR:-/tmp}/check.tries.$key"
pass_file="${TMPDIR:-/tmp}/check.pass.$key"
state=$( { git rev-parse HEAD; git diff "$base"; git status --porcelain --untracked-files=normal; } | cksum | cut -d' ' -f1)
if [ "$(cat "$pass_file" 2>/dev/null)" = "$state" ]; then
  exit 0
fi

if out=$(bash scripts/check.sh 2>&1); then
  rm -f "$tries_file"
  echo "$state" > "$pass_file"
  echo "check.sh passed"
  exit 0
fi

tries=$(( $(cat "$tries_file" 2>/dev/null || echo 0) + 1 ))
echo "$tries" > "$tries_file"
if [ "$tries" -ge 3 ]; then
  rm -f "$tries_file"
  echo '{"systemMessage": "check.sh still fails after 3 tries; stopping anyway. Rerun it before merging."}'
  exit 0
fi
echo "$out" | tail -60 >&2
echo "scripts/check.sh failed (try $tries of 3). Fix the failures above." >&2
exit 2

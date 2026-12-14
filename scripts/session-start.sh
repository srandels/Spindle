#!/bin/sh
# Runs when a Claude session opens this repository (.claude/settings.json).
# Turns on the repository's git hooks and says where things stand. Never fails.
cd "$(dirname "$0")/.." || exit 0
git config core.hooksPath .githooks 2>/dev/null
GIT_TERMINAL_PROMPT=0 git -c http.lowSpeedLimit=1 -c http.lowSpeedTime=10 fetch --quiet origin 2>/dev/null \
  || echo "Could not reach GitHub: what follows may be out of date."

branch=$(git branch --show-current 2>/dev/null)
echo "Spindle: on ${branch:-no branch}. How work reaches main is in docs/workflow.md."
if [ "$branch" = main ]; then
  echo "Start a branch before changing anything: git switch -c <topic> origin/main"
elif git merge-base --is-ancestor HEAD origin/main 2>/dev/null; then
  echo "Everything on this branch is already in main. Begin new work from origin/main."
else
  echo "$(git rev-list --count origin/main..HEAD 2>/dev/null) commit(s) not yet in main; $(git rev-list --count HEAD..origin/main 2>/dev/null) on main not yet here."
fi
if git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
  behind=$(git rev-list --count 'HEAD..@{u}')
  [ "$behind" -gt 0 ] && echo "Someone else has pushed $behind commit(s) to this branch: take them in before you commit."
fi
[ -n "$(git status --porcelain 2>/dev/null)" ] && echo "There are uncommitted changes here that this session did not make."
exit 0

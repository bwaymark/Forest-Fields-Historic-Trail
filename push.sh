#!/usr/bin/env bash
# Push changes to the Forest Fields Historic Trail repo.
# Usage:  ./push.sh "What changed"
#         ./push.sh            (uses a dated message)

set -euo pipefail

EXPECTED_REPO="bwaymark/Forest-Fields-Historic-Trail"
BRANCH="main"

# Run from the folder this script lives in.
cd "$(dirname "$0")"

# Must be the top of its own git repo, not a folder inside another one.
TOP=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [ "$TOP" != "$(pwd -P)" ]; then
  echo "Stopped: this folder isn't the top of its own git repo."
  echo "Git top level is: ${TOP:-none}"
  exit 1
fi

# Remote must point at the trail repo, nowhere else.
REMOTE=$(git remote get-url origin 2>/dev/null || true)
case "$REMOTE" in
  *"$EXPECTED_REPO"|*"$EXPECTED_REPO.git") ;;
  *)
    echo "Stopped: origin is '${REMOTE:-not set}', expected $EXPECTED_REPO."
    exit 1
    ;;
esac

# Must be on main.
CURRENT=$(git branch --show-current)
if [ "$CURRENT" != "$BRANCH" ]; then
  echo "Stopped: on branch '$CURRENT', expected '$BRANCH'."
  exit 1
fi

# Leave out macOS clutter.
grep -qxF ".DS_Store" .gitignore 2>/dev/null || echo ".DS_Store" >> .gitignore

git add -A

if git diff --cached --quiet; then
  echo "Nothing to commit."
else
  MESSAGE="${1:-Update $(date '+%Y-%m-%d %H:%M')}"
  echo "Changes to commit:"
  git diff --cached --stat
  git commit -m "$MESSAGE"
fi

# Pick up any edits made on GitHub first, then push.
git pull --rebase origin "$BRANCH"
git push origin "$BRANCH"

echo "Done: https://github.com/$EXPECTED_REPO"

#!/usr/bin/env bash
# Publish this directory to CloseFlow-Studio/closeflow-studio.github.io and turn on GitHub Pages.
# Requires: the repository already exists (created once in the browser) and `gh` is signed in.
# Run from the site directory:  bash push.sh
set -euo pipefail

REPO="Closeflow-Studio/closeflow-studio.github.io"
URL="https://closeflow-studio.github.io/"
BRANCH="main"
NAME="CloseFlow Studio"
EMAIL="365452446+Closeflow-Studio@users.noreply.github.com"

cd "$(dirname "$0")"

echo "==> checking repository $REPO"
if ! gh repo view "$REPO" >/dev/null 2>&1; then
  echo "!! $REPO was not found."
  echo "   Create it once (public, no README) at:"
  echo "   https://github.com/new?owner=Closeflow-Studio&name=closeflow-studio.github.io&visibility=public"
  exit 1
fi

echo "==> commit"
if [ ! -d .git ]; then
  git init -q -b "$BRANCH"
fi
git add -A
if git diff --cached --quiet; then
  echo "   nothing new to commit"
else
  GIT_AUTHOR_NAME="$NAME" GIT_AUTHOR_EMAIL="$EMAIL" \
  GIT_COMMITTER_NAME="$NAME" GIT_COMMITTER_EMAIL="$EMAIL" \
  git -c user.name="$NAME" -c user.email="$EMAIL" \
    commit -q -m "Publish CloseFlow Studio brand site"
  echo "   committed $(git rev-parse --short HEAD)"
fi

echo "==> push"
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$REPO.git"
if ! git push -u origin "$BRANCH"; then
  echo
  echo "!! push was rejected — the new repository already contains a commit (for example an auto-created README)."
  echo "   Either delete that commit, or run this once if the remote only holds GitHub's initial README:"
  echo "   git push --force origin $BRANCH"
  exit 1
fi

echo "==> enable GitHub Pages (branch: $BRANCH, path: /)"
payload='{"source":{"branch":"'"$BRANCH"'","path":"/"},"build_type":"legacy"}'
if ! printf '%s' "$payload" | gh api -X POST "repos/$REPO/pages" --input - >/dev/null 2>/tmp/pages_err; then
  if ! printf '%s' "$payload" | gh api -X PUT "repos/$REPO/pages" --input - >/dev/null 2>>/tmp/pages_err; then
    echo "   could not configure Pages through the API (the GitHub App may not have the Pages permission)."
    echo "   One-click fix: https://github.com/$REPO/settings/pages"
    echo "   Source: Deploy from a branch -> $BRANCH -> / (root) -> Save"
    cat /tmp/pages_err | tail -3
  fi
fi

echo "==> request a build"
gh api -X POST "repos/$REPO/pages/builds" >/dev/null 2>&1 || true

echo "==> status"
for i in $(seq 1 20); do
  status=$(gh api "repos/$REPO/pages" --jq '.status' 2>/dev/null || echo pending)
  echo "   pages status: $status"
  [ "$status" = "built" ] && break
  sleep 15
done
code=$(curl -s -o /dev/null -w "%{http_code}" "$URL")
echo "==> $URL -> HTTP $code"
echo "Done. If the code is not 200 yet, GitHub Pages can take a minute or two on first publish."
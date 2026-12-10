#!/usr/bin/env bash
set -euo pipefail

PROJECT_NAME="${1:?Usage: $0 <project_name> <tag_ref>}"
TAG_REF="${2:?Usage: $0 <project_name> <tag_ref>}"
STAGING_BRANCH="staging/formulas"
CONFIG_FILE="${PROJECTS_CONFIG:-.github/projects.yml}"

git config user.name "github-actions[bot]"
git config user.email "github-actions[bot]@users.noreply.github.com"

git fetch origin
git checkout main
git reset --hard origin/main

HAS_STAGED=false
if git show-ref --verify --quiet "refs/remotes/origin/${STAGING_BRANCH}"; then
  git checkout "origin/${STAGING_BRANCH}" -- Formula/ .pending-releases.txt 2>/dev/null || true
  if [ -s .pending-releases.txt ]; then
    HAS_STAGED=true
  fi
fi

mkdir -p Formula
if compgen -G "./staged-formulas/*.rb" > /dev/null; then
  cp -f ./staged-formulas/*.rb Formula/
fi
rm -rf ./staged-formulas

touch .pending-releases.txt
grep -v "^- ${PROJECT_NAME}:" .pending-releases.txt > .pending-releases.tmp || true
echo "- ${PROJECT_NAME}: ${TAG_REF}" >> .pending-releases.tmp
mv .pending-releases.tmp .pending-releases.txt

PROJECT_COUNT=0
if [ -f "$CONFIG_FILE" ]; then
  PROJECT_COUNT=$(grep -c '^[[:space:]]*-[[:space:]]*name:' "$CONFIG_FILE" || true)
fi

QUEUED_RUNS=0
if [ "$PROJECT_COUNT" -gt 1 ] && [ -n "${GH_TOKEN:-}" ] && [ -n "${REPO:-}" ] && [ -n "${WORKFLOW_FILE:-}" ] && [ -n "${CURRENT_RUN_ID:-}" ]; then
  QUEUED_RUNS=$(curl -fsSL \
    -H "Accept: application/vnd.github+json" \
    -H "Authorization: Bearer ${GH_TOKEN}" \
    "https://api.github.com/repos/${REPO}/actions/workflows/${WORKFLOW_FILE}/runs?per_page=20" \
    | jq --arg id "$CURRENT_RUN_ID" '
        [.workflow_runs[]
         | select((.id | tostring) != $id)
         | select(.status == "queued" or .status == "in_progress" or .status == "waiting" or .status == "pending")
        ] | length
      ')
fi

if [ "$QUEUED_RUNS" -gt 0 ]; then
  echo "Detected ${QUEUED_RUNS} queued/active run(s). Staging ${PROJECT_NAME} (${TAG_REF}) for combined commit..."
  git checkout -B "${STAGING_BRANCH}" main
  git add Formula/ .pending-releases.txt
  if ! git diff --cached --quiet; then
    git commit -m "stage(${PROJECT_NAME}): ${TAG_REF}"
    git push -f origin "${STAGING_BRANCH}"
  fi
  exit 0
fi

COMMIT_BODY=$(cat .pending-releases.txt)
rm -f .pending-releases.txt

git add Formula/

if git diff --cached --quiet; then
  echo "No formula changes to commit to main."
else
  git commit -m "chore(formula): update Homebrew formulas" -m "${COMMIT_BODY}"
  git push origin main
fi

if [ "$HAS_STAGED" = true ]; then
  git push origin --delete "${STAGING_BRANCH}" 2>/dev/null || true
fi
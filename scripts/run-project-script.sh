#!/usr/bin/env bash
set -euo pipefail

PROJECT_NAME="${1:?Usage: $0 <project_name> <tag_ref> <linux_sha256> <macos_sha256>}"
TAG_REF="${2:?}"
LINUX_SHA256="${3:?}"
MACOS_SHA256="${4:?}"
CONFIG_FILE="${PROJECTS_CONFIG:-.github/projects.yml}"

if [ ! -f "$CONFIG_FILE" ]; then
  echo "Error: Projects config file '${CONFIG_FILE}' not found." >&2
  exit 1
fi

SCRIPT_PATH=$(awk -v target="$PROJECT_NAME" '
  function clean(val) {
    sub(/[[:space:]]+#.*$/, "", val)
    sub(/^[[:space:]]+/, "", val)
    sub(/[[:space:]]+$/, "", val)
    gsub(/^["'\'']|["'\'']$/, "", val)
    return val
  }
  /^[[:space:]]*-[[:space:]]*name:[[:space:]]*/ {
    line = $0
    sub(/^[[:space:]]*-[[:space:]]*name:[[:space:]]*/, "", line)
    found = (clean(line) == target)
    next
  }
  /^[[:space:]]*-[[:space:]]+/ {
    found = 0
    next
  }
  /^[^[:space:]]/ && !/^[[:space:]]*#/ {
    found = 0
    next
  }
  found && /^[[:space:]]*script:[[:space:]]*/ {
    s = $0
    sub(/^[[:space:]]*script:[[:space:]]*/, "", s)
    print clean(s)
    exit
  }
' "$CONFIG_FILE")

if [ -z "$SCRIPT_PATH" ]; then
  echo "Error: No script configured for project '${PROJECT_NAME}' in '${CONFIG_FILE}'." >&2
  exit 1
fi

if [ ! -f "$SCRIPT_PATH" ]; then
  echo "Error: Formula script '${SCRIPT_PATH}' not found." >&2
  exit 1
fi

chmod +x "$SCRIPT_PATH"
"$SCRIPT_PATH" "$TAG_REF" "$LINUX_SHA256" "$MACOS_SHA256"
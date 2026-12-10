#!/usr/bin/env bash
set -euo pipefail

PROJECT_NAME="${1:-}"
TAG_REF="${2:-}"
LINUX_SHA256="${3:-}"
MACOS_SHA256="${4:-}"
CONFIG_FILE="${PROJECTS_CONFIG:-.github/projects.yml}"

if [[ -z "$PROJECT_NAME" || -z "$TAG_REF" || -z "$LINUX_SHA256" || -z "$MACOS_SHA256" ]]; then
  echo "Error: Missing required arguments. Expected: <project_name> <tag_ref> <linux_sha256> <macos_sha256>" >&2
  exit 1
fi

if [ ! -f "$CONFIG_FILE" ]; then
  echo "Error: Projects config file '${CONFIG_FILE}' not found. Aborting process." >&2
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
  echo "Error: Project '${PROJECT_NAME}' is not configured with a 'script' entry in '${CONFIG_FILE}'. Aborting process." >&2
  exit 1
fi

if [ ! -f "$SCRIPT_PATH" ]; then
  echo "Error: Formula generation script not found for project '${PROJECT_NAME}' at path '${SCRIPT_PATH}'. Aborting process." >&2
  exit 1
fi

if [[ ! "$TAG_REF" =~ ^[vV]?[0-9]+\.[0-9]+\.[0-9]+(-[a-zA-Z0-9.]+)?$ ]]; then
  echo "Error: Invalid version format '$TAG_REF'. Expected format like v0.6.0, V0.6.0, or 0.6.0. Aborting process." >&2
  exit 1
fi

if [[ ! "$LINUX_SHA256" =~ ^[a-fA-F0-9]{64}$ ]]; then
  echo "Error: Invalid Linux SHA-256 hash '$LINUX_SHA256'. Expected a 64-character hex string. Aborting process." >&2
  exit 1
fi

if [[ ! "$MACOS_SHA256" =~ ^[a-fA-F0-9]{64}$ ]]; then
  echo "Error: Invalid macOS SHA-256 hash '$MACOS_SHA256'. Expected a 64-character hex string. Aborting process." >&2
  exit 1
fi

echo "All inputs and project scripts successfully validated for project '$PROJECT_NAME' (tag $TAG_REF) via '$SCRIPT_PATH'"
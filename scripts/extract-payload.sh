#!/usr/bin/env bash
set -euo pipefail

project_name="${1:-jar-cart}"
if [[ -z "$project_name" ]]; then
  project_name="jar-cart"
fi

tag_ref="${2:-}"
linux_sha256="${3:-}"
macos_sha256="${4:-}"
version="${tag_ref#v}"

{
  echo "project_name=${project_name}"
  echo "tag_ref=${tag_ref}"
  echo "version=${version}"
  echo "linux_sha256=${linux_sha256}"
  echo "macos_sha256=${macos_sha256}"
} >> "${GITHUB_OUTPUT}"
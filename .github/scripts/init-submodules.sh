#!/usr/bin/env bash
# Initialize submodules for a GitHub checkout of this GitLab project.
#
# .gitmodules on GitLab may use relative URLs (for example
# ../../../audio-library.git). Git resolves those against the superproject
# remote. On GitHub that remote is github.com, so this script points origin at
# the GitLab project for the duration of `git submodule init`, then restores
# it. Only .git/config in the job workspace is changed; .gitmodules is not.
#
# A submodule listed in .gitmodules with no gitlink (mode 160000) is skipped.
# Absolute URLs, including the current GitHub URLs for adl, nanopb and fatfs,
# are left unchanged.
set -euo pipefail

GITLAB_SUPER_URL="${GITLAB_SUPER_URL:-https://gitlab.com/ada23/embedded/stm32f4disco/projects.git}"

if [[ ! -f .gitmodules ]]; then
  echo "No .gitmodules; skipping submodule initialization"
  exit 0
fi

if ! command -v git >/dev/null 2>&1; then
  echo "git is required to initialize submodules" >&2
  exit 1
fi

# The workspace is often owned by the runner user while this script runs as root.
git config --global --add safe.directory "${GITHUB_WORKSPACE:-$(pwd)}" || true
git config --global --add safe.directory '*' || true

added_origin=0
origin_url=""
# Read the raw config value. `git remote get-url` applies insteadOf and can
# surface a credential that must not be written back into .git/config.
if git config --get remote.origin.url >/dev/null 2>&1; then
  origin_url="$(git config --get remote.origin.url)"
  git remote set-url origin "$GITLAB_SUPER_URL"
else
  git remote add origin "$GITLAB_SUPER_URL"
  added_origin=1
fi

restore_origin() {
  if [[ "$added_origin" == 1 ]]; then
    git remote remove origin >/dev/null 2>&1 || true
  elif [[ -n "$origin_url" ]]; then
    git remote set-url origin "$origin_url" || true
  fi
}
trap restore_origin EXIT

paths=()
skipped=0

while read -r key path; do
  [[ -z "${key:-}" ]] && continue
  name="${key#submodule.}"
  name="${name%.path}"

  mode="$(git ls-files -s -- "$path" | awk 'NR==1 { print $1 }')"
  if [[ "$mode" != "160000" ]]; then
    echo "Skipping submodule '${name}' (${path}): no gitlink in the index"
    git config --remove-section "submodule.${name}" >/dev/null 2>&1 || true
    skipped=$((skipped + 1))
    continue
  fi
  paths+=("$path")
done < <(git config -f .gitmodules --get-regexp '^submodule\..*\.path$' || true)

if [[ ${#paths[@]} -eq 0 ]]; then
  restore_origin
  trap - EXIT
  echo "Submodule initialization finished (0 initialized, ${skipped} skipped)"
  exit 0
fi

# init resolves relative URLs against the GitLab origin set above and records
# the absolute URL in .git/config. update then clones those recorded URLs.
git submodule init -- "${paths[@]}"
echo "Resolved submodule URLs:"
git config --get-regexp '^submodule\..*\.url' \
  | sed -E 's#://[^/@[:space:]]+:[^/@[:space:]]+@#://***:***@#' || true

restore_origin
trap - EXIT

git submodule update --init --recursive -- "${paths[@]}"
echo "Submodule initialization finished (${#paths[@]} initialized, ${skipped} skipped)"

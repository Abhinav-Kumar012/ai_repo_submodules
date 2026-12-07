#!/bin/sh
set -eu

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

if [ "$#" -ne 1 ]; then
    printf 'Usage: %s <submodule-path>\n' "$0" >&2
    exit 1
fi

SUB_PATH=$1

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || fail "Not inside a Git repository"
cd "$ROOT"

case "$SUB_PATH" in
    ""|/*|.|..|../*|*/../*|*/..|*/)
        fail "Submodule path must be a relative path inside the repository"
        ;;
esac

[ -f .gitmodules ] || fail "No .gitmodules file found"

INDEX_ENTRY=$(git ls-files --stage -- "$SUB_PATH")
if [ -n "$INDEX_ENTRY" ] && [ "${INDEX_ENTRY%% *}" != "160000" ]; then
    fail "Path is tracked but is not a submodule: $SUB_PATH"
fi

# Match the configured path and derive the corresponding URL key.
PATH_ENTRIES=$(git config -f .gitmodules --get-regexp '^submodule\..*\.path$' 2>/dev/null || true)
URL=
while read -r KEY PATH_VALUE; do
    if [ "$PATH_VALUE" = "$SUB_PATH" ]; then
        URL=$(git config -f .gitmodules "${KEY%.path}.url" 2>/dev/null || true)
        break
    fi
done <<EOF
$PATH_ENTRIES
EOF

[ -n "$URL" ] || fail "Submodule and URL not found for path: $SUB_PATH"

# Resolve the remote HEAD without cloning or fetching repository contents.
if ! REMOTE_HEAD=$(git ls-remote --exit-code "$URL" HEAD); then
    fail "Could not resolve remote HEAD for: $URL"
fi

SHA=$(printf '%s\n' "$REMOTE_HEAD" | awk 'NR == 1 {print $1}')
case "$SHA" in
    ""|*[!0-9a-fA-F]*)
        fail "Remote returned an invalid HEAD commit for: $URL"
        ;;
esac

# Add a missing gitlink or update the existing one directly in the index.
git update-index --add --cacheinfo 160000 "$SHA" "$SUB_PATH"

printf 'Submodule reference updated!\n'
printf 'Path: %s\n' "$SUB_PATH"
printf 'URL:  %s\n' "$URL"
printf 'SHA:  %s\n' "$SHA"
printf '\nNo repository contents were cloned or fetched.\n'

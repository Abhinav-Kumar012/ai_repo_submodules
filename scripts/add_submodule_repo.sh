#!/bin/sh
set -eu

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

if [ "$#" -ne 2 ]; then
    printf 'Usage: %s <repo-url> <destination-path>\n' "$0" >&2
    exit 1
fi

URL=$1
SUB_PATH=$2

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || fail "Not inside a Git repository"
cd "$ROOT"

[ -n "$URL" ] || fail "Repository URL cannot be empty"

case "$SUB_PATH" in
    ""|/*|.|..|../*|*/../*|*/..|*/)
        fail "Destination must be a relative path inside the repository"
        ;;
esac

if [ -e "$SUB_PATH" ] || [ -L "$SUB_PATH" ]; then
    fail "Destination already exists: $SUB_PATH"
fi

if [ -n "$(git ls-files --stage -- "$SUB_PATH")" ]; then
    fail "Destination is already tracked: $SUB_PATH (use scripts/update_submodule_ref.sh to update it)"
fi

NAME=$SUB_PATH

# Submodule names are their paths; do not overwrite an existing section.
if [ -f .gitmodules ]; then
    EXISTING_PATH=$(git config -f .gitmodules "submodule.$NAME.path" 2>/dev/null || true)
    if [ -n "$EXISTING_PATH" ]; then
        fail "Submodule already exists in .gitmodules at: $SUB_PATH"
    fi
fi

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

# Create the destination directory and any missing parent directories.
mkdir -p -- "$SUB_PATH" || fail "Could not create destination directory: $SUB_PATH"

# Record the submodule configuration and its gitlink directly in the index.
git config -f .gitmodules "submodule.$NAME.path" "$SUB_PATH"
git config -f .gitmodules "submodule.$NAME.url" "$URL"
git add -- .gitmodules
git update-index --add --cacheinfo 160000 "$SHA" "$SUB_PATH"

printf 'Submodule reference added!\n'
printf 'URL:  %s\n' "$URL"
printf 'Path: %s\n' "$SUB_PATH"
printf 'SHA:  %s\n' "$SHA"
printf '\nNo repository contents were cloned or fetched.\n'
printf "Commit with: git commit -m 'Add submodule %s'\n" "$NAME"

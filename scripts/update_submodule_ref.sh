
#!/bin/sh
set -eu

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <submodule-path>"
    exit 1
fi

SUB_PATH=$1

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || {
    echo "Error: Not inside a Git repository"
    exit 1
}

cd "$ROOT"

# Find submodule URL from .gitmodules
URL=""

for NAME in $(git config -f .gitmodules --name-only --get-regexp '^submodule\..*\.path$' |
    sed 's/^submodule\.//; s/\.path$//'); do

    PATH_VALUE=$(git config -f .gitmodules "submodule.$NAME.path")

    if [ "$PATH_VALUE" = "$SUB_PATH" ]; then
        URL=$(git config -f .gitmodules "submodule.$NAME.url")
        break
    fi
done

if [ -z "$URL" ]; then
    echo "Error: Submodule not found: $SUB_PATH"
    exit 1
fi

# Get latest remote HEAD SHA
SHA=$(git ls-remote "$URL" HEAD | awk 'NR==1 {print $1}')

if [ -z "$SHA" ]; then
    echo "Error: Could not retrieve remote HEAD SHA"
    exit 1
fi

# Update gitlink directly in index
git update-index --add --cacheinfo 160000 "$SHA" "$SUB_PATH"

echo "Submodule reference updated!"
echo "Path: $SUB_PATH"
echo "URL:  $URL"
echo "SHA:  $SHA"

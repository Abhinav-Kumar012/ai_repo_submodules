
#!/bin/sh
set -eu

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <repo-url> <destination-path>"
    exit 1
fi

URL=$1
PATH_DEST=$2

# Ensure we're inside a Git repository
ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || {
    echo "Error: Not inside a Git repository"
    exit 1
}

cd "$ROOT"

# Validate destination path
case "$PATH_DEST" in
    /*|..|../*|*/../*|*/..)
        echo "Error: Destination must be a relative path inside the repository"
        exit 1
        ;;
esac

if [ -e "$PATH_DEST" ]; then
    echo "Error: Destination already exists: $PATH_DEST"
    exit 1
fi

# Get latest commit SHA from remote HEAD (no clone/fetch)
SHA=$(git ls-remote "$URL" HEAD | awk 'NR==1 {print $1}')

if [ -z "$SHA" ]; then
    echo "Error: Could not retrieve remote HEAD SHA"
    exit 1
fi

# Generate a submodule name
NAME=$(basename "$PATH_DEST")

# Add submodule configuration
git config -f .gitmodules "submodule.$NAME.path" "$PATH_DEST"
git config -f .gitmodules "submodule.$NAME.url" "$URL"

# Stage .gitmodules
git add .gitmodules

# Add gitlink directly to the index (mode 160000)
git update-index --add --cacheinfo 160000 "$SHA" "$PATH_DEST"

echo "Submodule reference added!"
echo "URL:  $URL"
echo "Path: $PATH_DEST"
echo "SHA:  $SHA"
echo ""
echo "No repository contents were cloned."
echo "Commit with: git commit -m 'Add submodule $NAME'"

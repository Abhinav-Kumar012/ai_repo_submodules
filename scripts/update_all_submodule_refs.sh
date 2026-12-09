#!/usr/bin/env bash
# Update every submodule gitlink to its remote HEAD, in parallel, without
# cloning or fetching any submodule repository.
#
# For each submodule we run `git ls-remote <url> HEAD` (or the branch named
# in .gitmodules). That is a ref-only query: the server replies with a SHA
# and no objects/history are transferred, so huge repos (e.g. Lean) cost the
# same few kilobytes as tiny ones. Queries run --jobs at a time via xargs;
# only the (sequential, lock-safe) gitlink updates touch this repo's index.
#
# Usage:
#   update_all_submodule_refs.sh [--jobs N] [--dry-run | --check] [path ...]
#
# Options:
#   --jobs N     parallel ls-remote queries (default: 16)
#   --dry-run    report what would change, stage nothing
#   --check      like --dry-run, but exit 1 if any ref is outdated
#   path ...     only update these submodule paths
#
# If any remote cannot be resolved, nothing is staged and the script exits 1.

set -uo pipefail

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

# --- worker mode (invoked per submodule by xargs) ---------------------------
# --resolve-one <index> <url> <ref> <path>
# Writes "<path>\t<sha>" to $RESULT_DIR/<index>.result on success, or an
# empty $RESULT_DIR/<index>.failed marker (plus stderr in .err) on failure.
# Always exits 0 so xargs stays quiet; the parent aggregates failures.
if [[ "${1:-}" == "--resolve-one" ]]; then
    shift
    idx=$1 url=$2 ref=$3 path=$4
    out="$RESULT_DIR/$idx.result"
    err="$RESULT_DIR/$idx.err"
    if sha=$(git ls-remote --exit-code "$url" "$ref" 2>"$err" | awk 'NR == 1 { print $1 }') \
        && [[ $sha =~ ^[0-9a-fA-F]{40}$ || $sha =~ ^[0-9a-fA-F]{64}$ ]]; then
        printf '%s\t%s\n' "$path" "$sha" >"$out"
    else
        printf 'could not resolve %s for %s\n' "$ref" "$url" >>"$err"
        : >"$RESULT_DIR/$idx.failed"
    fi
    exit 0
fi

# --- main mode --------------------------------------------------------------
SCRIPT_ABS=$(cd "$(dirname "$0")" && pwd)/$(basename "$0")

JOBS=16
DRY_RUN=0
CHECK=0
FILTERS=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        --jobs | -j)
            [[ $# -ge 2 ]] || fail "--jobs requires a value"
            JOBS=$2
            shift 2
            ;;
        --jobs=*)
            JOBS=${1#--jobs=}
            shift
            ;;
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        --check)
            CHECK=1
            DRY_RUN=1
            shift
            ;;
        -h | --help)
            sed -n '2,20p' "$SCRIPT_ABS"
            exit 0
            ;;
        --)
            shift
            while [[ $# -gt 0 ]]; do
                FILTERS+=("$1")
                shift
            done
            ;;
        -*)
            fail "Unknown option: $1 (see --help)"
            ;;
        *)
            FILTERS+=("$1")
            shift
            ;;
    esac
done

[[ $JOBS =~ ^[0-9]+$ && $JOBS -ge 1 ]] || fail "--jobs must be a positive integer, got: $JOBS"

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || fail "Not inside a Git repository"
cd "$ROOT"
[ -f .gitmodules ] || fail "No .gitmodules file found"

RESULT_DIR=$(mktemp -d)
trap 'rm -rf "$RESULT_DIR"' EXIT
export RESULT_DIR

# Collect jobs: index -> (path, url, ref). Field order packed NUL-separated
# so paths containing spaces survive xargs intact.
PATHS=()
URLS=()
JOBS_FILE="$RESULT_DIR/jobs.nul"
: >"$JOBS_FILE"

while read -r key path; do
    [[ -n $key && -n $path ]] || continue
    name_key=${key%.path}
    url=$(git config -f .gitmodules "$name_key.url" 2>/dev/null || true)
    branch=$(git config -f .gitmodules "$name_key.branch" 2>/dev/null || true)
    [[ -n $url ]] || fail "Submodule has no URL in .gitmodules: $name_key"

    if [[ ${#FILTERS[@]} -gt 0 ]]; then
        matched=0
        for f in "${FILTERS[@]}"; do
            [[ $f == "$path" ]] && matched=1
        done
        [[ $matched -eq 1 ]] || continue
    fi

    ref=HEAD
    [[ -n $branch ]] && ref="refs/heads/$branch"

    PATHS+=("$path")
    URLS+=("$url")
    printf '%s\0%s\0%s\0%s\0' "${#PATHS[@]}" "$url" "$ref" "$path" >>"$JOBS_FILE"
done < <(git config -f .gitmodules --get-regexp '^submodule\..*\.path$' 2>/dev/null || true)

if [[ ${#FILTERS[@]} -gt 0 ]]; then
    for f in "${FILTERS[@]}"; do
        found=0
        for p in "${PATHS[@]}"; do
            [[ $p == "$f" ]] && found=1
        done
        [[ $found -eq 1 ]] || fail "Not a submodule path: $f"
    done
fi

TOTAL=${#PATHS[@]}
[ "$TOTAL" -gt 0 ] || fail "No submodules matched"

START=$SECONDS
printf 'Resolving %d submodule ref(s) with %d parallel job(s)...\n' "$TOTAL" "$JOBS"
xargs -0 -P "$JOBS" -n 4 "$SCRIPT_ABS" --resolve-one <"$JOBS_FILE"

# Aggregate failures; abort atomically (stage nothing) if any remote failed.
FAILED=0
for marker in "$RESULT_DIR"/*.failed; do
    [ -e "$marker" ] || continue
    idx=$(basename "$marker" .failed)
    FAILED=$((FAILED + 1))
    printf 'FAILED %s (%s):\n' "${PATHS[$((idx - 1))]}" "${URLS[$((idx - 1))]}" >&2
    sed 's/^/    /' "$RESULT_DIR/$idx.err" >&2
done
if [[ $FAILED -gt 0 ]]; then
    fail "$FAILED of $TOTAL remote(s) could not be resolved; no references were changed"
fi

UPDATED=0
UNCHANGED=0
for i in "${!PATHS[@]}"; do
    IFS=$'\t' read -r path sha <"$RESULT_DIR/$((i + 1)).result"
    current=$(git ls-files --stage -- "$path")
    cur_sha=$(printf '%s\n' "$current" | awk '$1 == "160000" { print $2; exit }')

    if [[ $sha == "$cur_sha" ]]; then
        UNCHANGED=$((UNCHANGED + 1))
        continue
    fi

    UPDATED=$((UPDATED + 1))
    if [[ $DRY_RUN -eq 1 ]]; then
        printf 'would update %s: %s -> %s\n' "$path" "${cur_sha:-<none>}" "$sha"
    else
        git update-index --add --cacheinfo 160000 "$sha" "$path" \
            || fail "Failed to stage gitlink update for: $path"
        printf 'updated %s: %s -> %s\n' "$path" "${cur_sha:-<none>}" "$sha"
    fi
done

ELAPSED=$((SECONDS - START))
if [[ $CHECK -eq 1 && $UPDATED -gt 0 ]]; then
    printf 'Check failed: %d of %d submodule ref(s) are outdated (%ss).\n' \
        "$UPDATED" "$TOTAL" "$ELAPSED" >&2
    exit 1
fi

printf 'Done in %ss: %d updated, %d unchanged, %d total.\n' "$ELAPSED" "$UPDATED" "$UNCHANGED" "$TOTAL"
if [[ $DRY_RUN -eq 1 ]]; then
    printf 'Dry run: no changes were staged.\n'
elif [[ $UPDATED -gt 0 ]]; then
    printf 'Staged %d gitlink update(s). Review with: git diff --cached\n' "$UPDATED"
fi

# ai_repo_submodules
ai repo for submodules (math proofs and stuff)

## Updating submodule references

Dependabot's `gitsubmodule` updater clones every submodule repository
(full history included) to find which branch a pinned SHA belongs to. With
large repos like Lean that times out, and `dependabot.yml` has no
shallow/parallel option for it — so Dependabot is no longer used here.

Instead, `.github/workflows/update-submodule-refs.yml` (daily) runs
`scripts/update_all_submodule_refs.sh`, which resolves the remote HEAD of
every submodule with `git ls-remote HEAD` — a ref-only query that transfers
no objects or history — in parallel, then stages the new gitlinks and opens
an auto-merging PR with all updates in one commit.

Run it manually:

```sh
# Preview only: which refs would move, and to what
./scripts/update_all_submodule_refs.sh --dry-run --jobs 32

# Stage the updates in the index (review with `git diff --cached`)
./scripts/update_all_submodule_refs.sh --jobs 32

# Update a single submodule, or fail CI if anything is outdated
./scripts/update_all_submodule_refs.sh src/lean/mathlib4
./scripts/update_all_submodule_refs.sh --check
```

Nothing is ever cloned or fetched: the script only writes new gitlink SHAs
into the index. To actually check out the submodules locally, use shallow
clones, e.g. `git clone --recurse-submodules --shallow-submodules <url>`.

# ai_repo_submodules

A curated index of interesting AI-related repositories from AI labs and the community, tracked as git submodules — spanning formal mathematics, formal verification, law, and more.

This repository does **not** vendor any of the tracked projects — it only pins specific commits (gitlinks) so you can see, diff, and bump what the AI labs and the community are publishing without cloning gigabytes of Lean builds.

## Why it's structured this way

Many tracked repositories are large (mathlib-scale Lean projects and beyond). Cloning everything is impractical, so this superproject records only:

- the submodule path and URL (`.gitmodules`), and
- the pinned commit SHA for each submodule.

Checking out the actual contents is opt-in and should be done shallowly (see [Cloning](#cloning)).

## Layout

Repositories are grouped by organization under [`src/`](src/) — one directory per owner (e.g. `src/openai`, `src/law`, `src/lean`). Folders are added as new sources appear; `.gitmodules` is the single source of truth for what's tracked, and this README intentionally doesn't enumerate them. To see the full list:

```sh
# all submodule paths
git config -f .gitmodules --get-regexp '^submodule\..*\.path$' | awk '{print $2}'

# repo count per top-level folder
git config -f .gitmodules --get-regexp '^submodule\..*\.path$' | awk '{print $2}' | cut -d/ -f1-2 | sort | uniq -c | sort -rn
```

Folders may nest (e.g. `src/deepmind/formal-papers/<era>`, owner-grouped trees under `src/law`, `src/science`, `src/individual`).

## Cloning

Clone without cloning submodules:
```sh
git clone https://github.com/Abhinav-Kumar012/ai_repo_submodules.git
```

Clone everything shallowly:

```sh
git clone --recurse-submodules --shallow-submodules https://github.com/Abhinav-Kumar012/ai_repo_submodules.git
```

Or check out only what you need:

```sh
git submodule update --init --depth 1 src/lean/mathlib4
```

## Maintenance

Submodule references are bumped automatically by `.github/workflows/update-submodule-refs.yml`, which runs daily and pushes any updates to `main`. The workflow does the equivalent of:

```sh
./scripts/update_all_submodule_refs.sh --jobs 32
```

That script resolves every submodule's remote HEAD with `git ls-remote` — a ref-only query that transfers no objects or history, so multi-gigabyte repos cost the same as tiny ones — in parallel, then stages the new gitlinks. It never clones or fetches anything. Useful flags:

```sh
# Preview which refs would move, stage nothing
./scripts/update_all_submodule_refs.sh --dry-run --jobs 32

# Fail (exit 1) if any ref is outdated — for CI
./scripts/update_all_submodule_refs.sh --check

# Update a single submodule
./scripts/update_all_submodule_refs.sh src/lean/mathlib4
```

To add a new submodule (also without cloning):

```sh
./scripts/add_submodule_repo.sh <repo-url> <destination-path>
```

To bump a single submodule to its remote HEAD by hand:

```sh
./scripts/update_submodule_ref.sh <submodule-path>
```

## Notes

- Upstream licenses apply to each submodule; see the individual repositories.
- No submodule contents are vendored here — every path is a gitlink.
- The list of tracked repositories lives in `.gitmodules` and may grow over time.

## Licensing and Third-Party Content

This repository contains references to third-party projects through Git submodules.

I do not claim ownership of any third-party projects or their contents. Each submodule remains the property of its respective authors and contributors and is governed by its own license.

The license of this repository applies only to original contributions made by me, excluding third-party materials.

Please refer to the respective upstream repositories for their licensing terms.

# ai_repo_submodules

A curated index of interesting AI-related repositories from AI labs and the community, tracked as git submodules — spanning formal mathematics, formal verification, law, and more.

This repository does **not** vendor any of the tracked projects — it only pins specific commits (gitlinks) so you can see, diff, and bump what the AI labs and the community are publishing without cloning gigabytes of Lean builds.

## Why it's structured this way

Many tracked repositories are large (mathlib-scale Lean projects and beyond). Cloning everything is impractical, so this superproject records only:

- the submodule path and URL (`.gitmodules`), and
- the pinned commit SHA for each submodule.

Checking out the actual contents is opt-in and should be done shallowly (see [Cloning](#cloning)).

## Layout

Repositories are grouped by organization under [`src/`](src/). Folders are added as new sources appear; `.gitmodules` is the source of truth for what's tracked.

- **[`src/openai`](src/openai/)** — OpenAI's formal-math releases and proofs.
- **[`src/anthropic`](src/anthropic/)** — Anthropic's formal-math research artifacts.
- **[`src/deepmind`](src/deepmind/)** — Google DeepMind's formalization corpus, including the era-organized `formal-papers` Lean libraries alongside benchmarks and verification projects.
- **[`src/google-research`](src/google-research/)** — Google Research's Lean 4 formalization of the symmetric q-stability conjecture for Boolean functions (arXiv:2612.11578).
- **[`src/AxiomMath`](src/AxiomMath/)** — Axiom Math's formal-math releases and proofs from AxiomProver: the CFSG formalization, IMO 2026 / Putnam 2025 solutions, and formalizations of research papers.
- **[`src/epoch-research`](src/epoch-research/)** — Epoch AI's AI-in-math research artifacts: the LeanOpenProblems benchmark and results, plus the `ai-math-arxiv` dataset behind their AI-use-in-math-research explorer.
- **[`src/lean`](src/lean/)** — the Lean ecosystem core (toolchain, mathlib, batteries) and adjacent formalization projects built on it.
- **[`src/rocq-prover`](src/rocq-prover/)** — the Rocq (formerly Coq) proof assistant ecosystem: the compiler, standard library, platform tooling and docs, Equations, and MetaRocq.
- **[`src/theorem-labs`](src/theorem-labs/)** — Theorem's OSS Verify program: formal verification of open-source fuzz targets (RISC-V binaries) with machine-checked Rocq proofs.
- **[`src/amazon`](src/amazon/)** — Amazon's formal verification and policy projects.
- **[`src/gov`](src/gov/)** — government repositories from around the world (currently UK: BEIS / UK AI Security Institute, including the Inspect AI evaluation framework and its Kubernetes sandbox).
- **[`src/meridianlabs-ai`](src/meridianlabs-ai/)** — Meridian Labs' tooling, including Inspect Scout for analyzing Inspect AI evaluation logs at scale.
- **[`src/METR`](src/METR/)** — METR's Hawk platform for running Inspect AI evaluations at scale in the cloud.
- **[`src/lexifina`](src/lexifina/)** — formalized law and tax code.
- **[`src/individual`](src/individual/)** — independent contributors' projects.
- **[`src/group`](src/group/)** — collaborative / community group efforts.
- **[`src/lists`](src/lists/)** — curated lists and indexes of AI-related repositories and resources.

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
./scripts/add_sumodule_repo.sh <repo-url> <destination-path>
```

To bump a single submodule to its remote HEAD by hand:

```sh
./scripts/update_submodule_ref.sh <submodule-path>
```

## Notes

- Upstream licenses apply to each submodule; see the individual repositories.
- No submodule contents are vendored here — every path is a gitlink.
- The list of tracked repositories lives in `.gitmodules` and may grow over time.

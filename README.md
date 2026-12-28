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
- **[`src/deepmind`](src/deepmind/)** — Google DeepMind's formalization corpus, including the era-organized `formal-papers` Lean libraries, benchmarks and verification projects, plus the AlphaGeometry olympiad-geometry provers.
- **[`src/google-research`](src/google-research/)** — Google Research's Lean 4 formalization of the symmetric q-stability conjecture for Boolean functions (arXiv:2612.11578).
- **[`src/math-inc`](src/math-inc/)** — Math, Inc.'s Gauss-autoformalized Lean results: sphere packing in dimensions 8 and 24, the strong PNT, the Riemann Hypothesis for curves, Kakeya over finite fields, the FRI protocol's security proof, and Erdős 1196.
- **[`src/harmonic-ai`](src/harmonic-ai/)** — Harmonic's Aristotle: Lean proofs for IMO 2025 (gold-medal performance).
- **[`src/MoonshotAI`](src/MoonshotAI/)** — Moonshot/Kimi: the Kimina Prover (paper and artifacts) and the CombiBench combinatorics benchmark.
- **[`src/deepseek-ai`](src/deepseek-ai/)** — DeepSeek-Prover-V2: subgoal-decomposition RL prover for Lean 4.
- **[`src/Huawei-AI4Math`](src/Huawei-AI4Math/)** — Mathesis: natural language → Lean formalization pipeline (Gaokao benchmark).
- **[`src/MiniMax-AI`](src/MiniMax-AI/)** — MiniMax research artifacts, including Lean-verified counterexamples to the bent-function conjectures (Tokareva).
- **[`src/ByteDance-Seed`](src/ByteDance-Seed/)** — ByteDance Seed's formal provers: Seed-Prover 1.0/1.5 (IMO 2025 silver; 88% on PutnamBench).
- **[`src/Goedel-LM`](src/Goedel-LM/)** — Goedel-Prover and Goedel-Prover-V2, open-source frontier Lean provers (PutnamBench leaders at release).
- **[`src/princeton-pli`](src/princeton-pli/)** — Goedel-Prover-V3, current open-weights PutnamBench leader.
- **[`src/Tencent-Hunyuan`](src/Tencent-Hunyuan/)** — Tencent Hunyuan's Hy4 / HyProver results and traces (HYM140; five problems include Lean proofs).
- **[`src/stepfun-ai`](src/stepfun-ai/)** — StepFun's Prover (tool-integrated RL proving) and Formalizer (Lean autoformalization).
- **[`src/multimodal-art-projection`](src/multimodal-art-projection/)** — OProver: unified retrieval + feedback agentic prover with full training stack.
- **[`src/mistralai`](src/mistralai/)** — Mistral's Leanstral tooling: `LeanstralSafeVerify` (Lean code verifier for proof engineering) and `FLTEval` (Fermat's Last Theorem Lean eval harness).
- **[`src/ImperialCollegeLondon`](src/ImperialCollegeLondon/)** — the FLT project: the ongoing Lean formalization of Fermat's Last Theorem.
- **[`src/AxiomMath`](src/AxiomMath/)** — Axiom Math's formal-math releases and proofs from AxiomProver: the CFSG formalization, IMO 2026 / Putnam 2025 solutions, and formalizations of research papers.
- **[`src/epoch-research`](src/epoch-research/)** — Epoch AI's AI-in-math research artifacts: the LeanOpenProblems benchmark and results, plus the `ai-math-arxiv` dataset behind their AI-use-in-math-research explorer.
- **[`src/facebookresearch`](src/facebookresearch/)** — Meta's ATLAS: a dependency graph of formalizable mathematics and science (Lean), spanning biology, economics, materials science, chemistry and more.
- **[`src/lean-dojo`](src/lean-dojo/)** — LeanDojo: QuantumLean-Bench, a quantum-science reasoning benchmark with Lean formalizations (AI4Physics @ ICML 2026).
- **[`src/richardsondx`](src/richardsondx/)** — the Science in Lean program: Lean libraries for astronomy, chemistry, biology, earth and climate science, neuroscience, medicine, ecology, materials science and physics, plus the program hub.
- **[`src/science`](src/science/)** — independent science-formalization projects, grouped by owner: `lamm-mit/FormalGen`, `souspilot/Lean4PHYS_WIP`, `jmeadows17/formal-science`, `QuAIR/Lean-QIT`, `QudeLeap/Lean-QuantumAlg`, `LionSR/QICLean`, `physical-superintelligence/oqp-batch-2026`, `eic/EpsilonEridani`, `humanfia/hoa` (IMO/IPhO/IChO/IBO).
- **[`src/lean`](src/lean/)** — the Lean ecosystem core (toolchain, mathlib, batteries) and adjacent formalization projects built on it, including the AI-authored [`TauCeti`](src/lean/TauCeti/) library (with its human-steered [`TauCetiRoadmap`](src/lean/TauCetiRoadmap/) and AI review machinery [`TauCetiReview`](src/lean/TauCetiReview/)).
- **[`src/rocq-prover`](src/rocq-prover/)** — the Rocq (formerly Coq) proof assistant ecosystem: the compiler, standard library, platform tooling and docs, Equations, and MetaRocq.
- **[`src/theorem-labs`](src/theorem-labs/)** — Theorem's OSS Verify program: formal verification of open-source fuzz targets (RISC-V binaries) with machine-checked Rocq proofs.
- **[`src/amazon`](src/amazon/)** — Amazon's formal verification and policy projects.
- **[`src/gov`](src/gov/)** — government repositories from around the world (currently UK: BEIS / UK AI Security Institute, including the Inspect AI evaluation framework and its Kubernetes sandbox).
- **[`src/meridianlabs-ai`](src/meridianlabs-ai/)** — Meridian Labs' tooling, including Inspect Scout for analyzing Inspect AI evaluation logs at scale.
- **[`src/METR`](src/METR/)** — METR's Hawk platform for running Inspect AI evaluations at scale in the cloud.
- **[`src/lexifina`](src/lexifina/)** — formalized law and tax code, including `china-law`, the China law-history corpus.
- **[`src/law`](src/law/)** — independent legal-formalization projects, grouped by owner: `lean-cn-law` (China), `lean-ch-law` (Switzerland), `portugalean` (Portugal), `lean-brlaw` (Brazil), `lean-canadian-law` / `lean-qc-law` / `lean-on-law` (Canada), `ValentinStrach/eu-law-lean` (EU regulations and directives) and `pzauner/eu-law-lean` (AI Act, GDPR, DSA, DMA), `dvns-law` (Italy), and `legal-lean` (framework).
- **[`src/individual`](src/individual/)** — independent contributors' projects, including Vasily Ilin's Lean Pool (`Vilin97/lean-pool`), an arXiv-style archive of Lean formalization projects.
- **[`src/group`](src/group/)** — collaborative / community group efforts.
- **[`src/lists`](src/lists/)** — curated lists and indexes of AI-related repositories and resources, including `lexifina/awesome-formal-law` (index of law-formalization projects).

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

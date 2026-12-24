# Threat model: rattle-arcade

## What the project is

Three command-line SVG generators (`swarm.rt`, `maze.rt`, `ridge.rt`, sharing `common.rt`) written in the Rust dialect of Rattle. Each takes an optional `u32` seed (maze also `--solve`) and prints an SVG document to stdout. `build.sh mac` strips Rattle annotations into temporary `.rs` copies and compiles them with rustc; `build.sh rattle` builds them natively with Bazel and the Rattle toolchain. `preview.sh` and `Arcade.command` regenerate the files in `previews/`, which the README embeds and GitHub renders.

## In scope

- Argument parsing in `common.rt` (`options`).
- Every byte the generators print: SVG/XML well-formedness and whether any input can reach element names, attribute values or text (SVG/XML injection, script in SVG).
- Arithmetic in the generators (overflow, out-of-bounds indexing, infinite loops) for every `u32` seed.
- `build.sh`, `preview.sh`, `Arcade.command`: quoting of `RATTLE_HOME`, the seed and file paths.

## Adversarial inputs

- argv: the seed string (non-numeric, signs, whitespace, very long), extra arguments, `--solve` on non-maze generators.
- The `Arcade.command` prompt line.
- `RATTLE_HOME` (path with quotes, spaces or newlines, which `build.sh` writes into `MODULE.bazel` and `.bazelrc`).

## Trusted

- The `.rt` sources in this repository, rustc 1.92, Python 3, the upstream Rattle toolchain at the pinned revision, Bazel.
- The browser or viewer that renders an SVG which contains only `svg`, `rect`, `g` and `polyline` elements with numeric attributes and fixed colours.

## Out of scope

- Visual quality or randomness quality of the LCG (it is not meant to be cryptographic).
- Panics on invalid arguments: these are the intended error path, provided they print nothing to stdout that is not valid SVG.
- The native AnTT proofs themselves (report soundness bugs upstream).

## Severity rubric

- Critical: any argv or prompt input makes a generator emit attacker-chosen markup (for example `<script>` or event-handler attributes) into an SVG that `preview.sh` writes to `previews/`.
- High: a seed makes a generator emit malformed XML, out-of-bounds geometry that `check.py` should reject, or an unsolvable or multiply connected maze while `check.py` passes; shell injection through `RATTLE_HOME` or the seed in the scripts.
- Medium: a seed causes a panic, overflow or non-terminating loop in a generator; `preview.sh` leaves a truncated SVG in place of the old one.
- Low: inconsistent error messages, reproducibility differences between the mac and native builds.

## Useful proof-of-concept types

- A command line such as `build/mac/maze/maze <seed> [args]` with the offending stdout or exit status.
- A seed added to the list in `check.py` that makes it fail.
- A `RATTLE_HOME` value and the resulting `build/rattle/MODULE.bazel` contents.

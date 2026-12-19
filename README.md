# Rattle Arcade

[All Rattle projects](https://github.com/asdat/awesome-rattle) · [Checks](https://github.com/asdat-games/rattle-arcade/actions) · [Apache 2.0](LICENSE)

Three deterministic SVG generators written in the Rust dialect of Rattle. Start with seed 42, then try any unsigned 32-bit integer.

![Ridge sunset](previews/ridge.svg)

| Swarm · 24 sprites | Maze · 23 × 15 | Solution |
| --- | --- | --- |
| ![Sprites](previews/swarm.svg) | ![Maze](previews/maze.svg) | ![Solved maze](previews/solution.svg) |
| [Source](swarm.rt) | [Source](maze.rt) | [Mountain source](ridge.rt) |

## Run

```sh
./build.sh mac
./preview.sh mac 42
python3 check.py mac
build/mac/maze/maze 17 --solve > route-17.svg
```

The mac target works with rustc 1.92 on macOS and Linux. It removes Rattle annotations in temporary copies. On macOS, double-click Arcade.command to regenerate the four files in previews and open the folder.

For the experimental native target install [setup-rattle](https://github.com/asdat/setup-rattle) and Bazelisk as bazel, then run `./build.sh rattle` and `python3 check.py rattle`. The black-box suite checks 32 seeds for SVG bounds, symmetry, connectivity, a unique path and solution validity. These tests are separate from native proofs.

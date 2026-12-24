# Patch guidelines: rattle-arcade

- Keep fixes narrow; do not change the art, sizes or colours for a security fix.
- Keep generators deterministic: the same seed must keep producing the same SVG unless the finding is about that output.
- Only numeric values and fixed literals may be formatted into SVG output.
- Keep Rattle annotations (`ensures`, `#![dialect(Rust)]`) on their own lines so `build.sh mac` can strip them.
- Add a regression: a seed or assertion in `check.py`.
- Run: `./build.sh mac && python3 check.py mac` (rustc 1.92, Python 3), or the Docker check in `.oss-scanner/Dockerfile`. If you touched `.rt` files and have the native toolchain, also `./build.sh rattle && python3 check.py rattle`. No formatter; match the surrounding style.

#!/bin/sh
set -eu
cd "$(dirname "$0")"
mode=${1:-mac}
case "$mode" in
  mac) ;;
  rattle)
    root=$(cd "${RATTLE_HOME:?Set RATTLE_HOME to the upstream rattle/ directory}" && pwd)
    test -x "$root/build/rattle" || { echo "Bootstrap Rattle first" >&2; exit 1; }
    mkdir -p build/rattle
    cp "$root/tests/outside/.bazelversion" build/rattle/
    printf 'bazel_dep(name="rattle")\nlocal_path_override(module_name="rattle", path="%s")\n' "$root" > build/rattle/MODULE.bazel
    printf 'try-import %s/user.bazelrc\n' "$root" > build/rattle/.bazelrc
    ;;
  *) echo "Use mac or rattle" >&2; exit 2 ;;
esac
for name in swarm maze ridge; do
    dest=build/$mode/$name
    mkdir -p "$dest/src"
    if [ "$mode" = mac ]; then
        for file in common "$name"; do
            out=$file
            if [ "$file" = "$name" ]; then out=main; fi
            sed '/^#!\[dialect(Rust)\]/d; /^[[:space:]]*ensures.*{/d' "$file.rt" > "$dest/src/$out.rs"
        done
        rustc --edition 2024 -C overflow-checks=yes -O "$dest/src/main.rs" -o "$dest/$name"
    else
        mkdir -p "$dest/proofs"
        echo "pub from Rattle.core.specs.Lemmas.Auto use auto as default_tactic" > "$dest/proofs/Lib.antt"
        cp common.rt "$dest/src/"
        cp "$name.rt" "$dest/src/main.rt"
        printf 'load("@rattle//bazel:rules.bzl", "rattle_binary")\nrattle_binary(name="%s", deps=["@rattle//library/std"])\n' "$name" > "$dest/BUILD.bazel"
    fi
done
if [ "$mode" = rattle ]; then
    cd build/rattle
    bazel build //swarm:swarm //maze:maze //ridge:ridge
fi

#!/bin/sh
set -eu
cd "$(dirname "$0")"
dir=build/${1:-mac}
if [ "$dir" = build/rattle ]; then dir=$dir/bazel-bin; fi
seed=${2:-42}
mkdir -p previews
for name in swarm maze ridge; do
    "$dir/$name/$name" "$seed" > "previews/$name.svg.tmp"
    mv "previews/$name.svg.tmp" "previews/$name.svg"
done
"$dir/maze/maze" "$seed" --solve > previews/solution.svg.tmp
mv previews/solution.svg.tmp previews/solution.svg

#!/bin/sh
set -eu
cd "$(dirname "$0")"
printf 'Seed (Enter for random) > '
read -r seed
if [ -z "$seed" ]; then seed=$(od -An -N4 -tu4 /dev/urandom | tr -d ' '); fi
case "$seed" in *[!0-9]*) echo "Enter an integer from 0 to 4294967295"; exit 1 ;; esac
./build.sh mac
./preview.sh mac "$seed"
echo "Seed $seed saved in previews"
open previews

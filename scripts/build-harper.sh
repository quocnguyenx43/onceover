#!/bin/bash
# Builds the Harper library into build/harper/libonceover_harper.a. Does nothing if it is up to date.
set -euo pipefail
cd "$(dirname "$0")/.."

out=build/harper/libonceover_harper.a
if [[ -f $out && -z $(find harper scripts/build-harper.sh -path harper/target -prune -o -type f -newer "$out" -print -quit) ]]; then
    echo "$out is up to date"
    exit 0
fi

export MACOSX_DEPLOYMENT_TARGET=26.0
cargo build --manifest-path harper/Cargo.toml --release --locked --target aarch64-apple-darwin
mkdir -p "$(dirname "$out")"
cp harper/target/aarch64-apple-darwin/release/libonceover_harper.a "$out"
echo "Built $out"

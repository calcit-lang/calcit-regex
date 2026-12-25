#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

mkdir -p components

cargo build \
  --manifest-path wasi-component/Cargo.toml \
  --locked \
  --target wasm32-unknown-unknown \
  --release

wasm-tools component new \
  wasi-component/target/wasm32-unknown-unknown/release/calcit_regex_wasi_component.wasm \
  -o components/calcit-regex.wasm

wasm-tools validate --features all components/calcit-regex.wasm

if command -v shasum >/dev/null 2>&1; then
  SHA256="$(shasum -a 256 components/calcit-regex.wasm | awk '{print $1}')"
else
  SHA256="$(sha256sum components/calcit-regex.wasm | awk '{print $1}')"
fi

echo "Built components/calcit-regex.wasm ($(wc -c < components/calcit-regex.wasm | tr -d ' ') bytes)"
echo "sha256: $SHA256"

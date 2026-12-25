#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

COMPONENT="$ROOT_DIR/components/calcit-regex.wasm"
if [[ ! -f "$COMPONENT" ]]; then
  echo "error: missing prebuilt component at $COMPONENT" >&2
  exit 1
fi

echo "==> 1. Verify caps manifest and component SHA-256"
caps verify

EXPECTED_SHA="$(awk '/:sha256 / { gsub(/^\|/, "", $2); print $2; exit }' deps.cirru)"
if command -v shasum >/dev/null 2>&1; then
  ACTUAL_SHA="$(shasum -a 256 "$COMPONENT" | awk '{print $1}')"
else
  ACTUAL_SHA="$(sha256sum "$COMPONENT" | awk '{print $1}')"
fi
if [[ -z "$EXPECTED_SHA" || "$ACTUAL_SHA" != "$EXPECTED_SHA" ]]; then
  echo "error: component SHA-256 mismatch (expected=$EXPECTED_SHA, actual=$ACTUAL_SHA)" >&2
  exit 1
fi
echo "SHA-256 verified: $ACTUAL_SHA"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

cat <<EOF > "$TMP_DIR/calcit.cirru"
{} (:about "|wasi dual-backend regression") (:package |regex-wit-smoke)
  :entries $ {}
    :default $ {} (:init-fn |regex-wit-smoke.main/main!) (:reload-fn |regex-wit-smoke.main/reload!) (:version |0.1.0) (:mode :native)
      :modules $ [] |$ROOT_DIR/calcit.cirru
  :files $ {}
    |regex-wit-smoke.main $ %{} :FileEntry
      :defs $ {}
        |main! $ %{} :CodeEntry (:doc |) (:examples $ [])
          :code $ quote
            defn main! ()
              assert= (Result :ok true) (is-match |\d+ |abc123)
              assert= (Result :ok false) (is-match |\d+ |abc)
              assert= true (.err? (is-match |[ |abc))
              assert= (Result :ok (Some |12)) (find-first |\d+ |a12b34)
              assert= true (.some? (.unwrap (find-first |\d+ |a12b34)))
              assert= |12 (.unwrap (.unwrap (find-first |\d+ |a12b34)))
              assert= (Result :ok None) (find-first |\d+ |abc)
              assert= true (.none? (.unwrap (find-first |\d+ |abc)))
              assert= true (.err? (find-first |[ |abc))
              assert= (Result :ok ([] |12 |34)) (find-all |\d+ |a12b34)
              assert= (Result :ok ([])) (find-all |\d+ |abc)
              assert= true (.err? (find-all |[ |abc))
              assert= (Result :ok ([] |a |b |c)) (split-all |[,;]+ |a,b;c)
              assert= true (.err? (split-all |[ |a,b;c))
              assert= (Result :ok |aXbXc) (replace-all |\d+ |a12b34c |X)
              assert= true (.err? (replace-all |[ |a12b34c |X))
              println |wasi-wit-regression-passed!
          :schema $ quote $ Fn (-> Unit) (:features :io)
        |reload! $ %{} :CodeEntry (:doc |) (:examples $ [])
          :code $ quote
            defn reload! () &unit
          :schema $ quote $ Fn (-> Unit)
      :ns $ %{} :NsEntry (:doc |)
        :code $ quote
          ns regex-wit-smoke.main
            :require
              regex.wit :refer $ is-match find-first find-all split-all replace-all
EOF

echo "==> 2. Compose WASI 0.3 component via calcit wasi"
calcit "$TMP_DIR/calcit.cirru" wasi \
  -o "$TMP_DIR/program.wasm" \
  --compose "calcit:regex/ops@0.1.0=$COMPONENT"

if command -v wasmtime >/dev/null 2>&1; then
  echo "==> 3. Execute composed WASI 0.3 component in wasmtime"
  wasmtime run \
    -S p3 \
    -W component-model-more-async-builtins=y \
    -W component-model-async-stackful=y \
    "$TMP_DIR/program.wasm"
else
  echo "==> 3. Skip wasmtime execution (wasmtime not installed)"
fi

HOST_DYLIB="${CALCIT_WASI_HOST_DYLIB:-}"
if [[ -z "$HOST_DYLIB" ]]; then
  for candidate in \
    "$ROOT_DIR/.calcit/modules/calcit_wasmtime/dylibs/libcalcit_wasmtime.dylib" \
    "$ROOT_DIR/.calcit/modules/calcit_wasmtime/dylibs/libcalcit_wasmtime.so" \
    "$HOME/.config/calcit/modules/calcit_wasmtime/dylibs/libcalcit_wasmtime.dylib" \
    "$HOME/.config/calcit/modules/calcit_wasmtime/dylibs/libcalcit_wasmtime.so"; do
    if [[ -f "$candidate" ]]; then
      HOST_DYLIB="$candidate"
      break
    fi
  done
fi

if [[ -n "$HOST_DYLIB" && -f "$HOST_DYLIB" ]]; then
  echo "==> 4. Execute Native calcit_wasmtime auto-bridge regression ($HOST_DYLIB)"
  CALCIT_WASI_HOST_DYLIB="$HOST_DYLIB" calcit eval --dep "$ROOT_DIR/calcit.cirru" '
ns eval.wit-regression
  :require
    regex.wit :refer $ is-match find-first find-all split-all replace-all
do
  assert= (Result :ok true) (is-match |\d+ |abc123)
  assert= (Result :ok false) (is-match |\d+ |abc)
  assert= true (.err? (is-match |[ |abc))
  assert= (Result :ok (Some |12)) (find-first |\d+ |a12b34)
  assert= true (.some? (.unwrap (find-first |\d+ |a12b34)))
  assert= |12 (.unwrap (.unwrap (find-first |\d+ |a12b34)))
  assert= (Result :ok None) (find-first |\d+ |abc)
  assert= true (.none? (.unwrap (find-first |\d+ |abc)))
  assert= true (.err? (find-first |[ |abc))
  assert= (Result :ok ([] |12 |34)) (find-all |\d+ |a12b34)
  assert= (Result :ok ([])) (find-all |\d+ |abc)
  assert= true (.err? (find-all |[ |abc))
  assert= (Result :ok ([] |a |b |c)) (split-all |[,;]+ |a,b;c)
  assert= true (.err? (split-all |[ |a,b;c))
  assert= (Result :ok |aXbXc) (replace-all |\d+ |a12b34c |X)
  assert= true (.err? (replace-all |[ |a12b34c |X))
  println |native-wit-regression-passed!
'
else
  echo "==> 4. Skip Native calcit_wasmtime bridge (set CALCIT_WASI_HOST_DYLIB=/path/to/libcalcit_wasmtime.{dylib,so} to enable)"
fi

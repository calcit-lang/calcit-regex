## Calcit binding to Rust `regex`

> Rust library for Calcit runtime.

<a href="https://repo.calcit-lang.org/calcit-viewer/?repo=calcit-lang/calcit-regex" target="_blank" rel="noopener noreferrer">Browse <code>calcit.cirru</code> online in Calcit Viewer</a>

### 使用者影响

正式版 **0.2.1** 配对 Calcit **0.76.1**，在纯 Static Core 便携命名空间 `regex.nfa` 中新增 `find-first` 与 `replace-first`，补齐零长匹配（`a*`、`^`、`$`）、贪婪/重叠边界与 Unicode 的 Native/JS/WASM 三后端回归测试，保持与 `0.2.0` 完全向后兼容（0 breaking）。

历史版本：正式版 **0.2.0** 配对 Calcit **0.74.4**，在保留原有原生 Rust `regex` 动态库接口（`regex.core`）的同时新增 **100% 纯 Static Core** 便携命名空间 `regex.glob` 与 `regex.nfa`；正式版 **0.1.23** 配对 Calcit **0.66.0**，正式版 **0.1.22** 配对 Calcit **0.66.0-rc.1**，正式版 **0.1.21** 配对 Calcit **0.65.0-rc.1**，正式版 **0.1.20** 配对 Calcit **0.64.0**，正式版 **0.1.19** 配对 Calcit **0.63.0**，正式版 **0.1.18** 配对 Calcit **0.62.0**；**0.1.17** 配对预发布 Calcit **0.62.0-alpha.4**，升级时请同步工具链并用锁定的 Cargo 依赖重建目标架构的动态库。已发布 **0.1.16** 配对 **0.61.0**。已发布 **0.1.15** 配对 **0.60.1**、**0.1.14** 配对 **0.58.2**、**0.1.13** 配对 **0.58.1**、**0.1.12** 配对 **0.58.0**、**0.1.11** 配对 **0.57.0**、**0.1.10** 配对 **0.53.0**；**0.1.9** 和 **0.1.8** 配对 Calcit **0.52.0**，**0.1.7** 配对 **0.51.0**，**0.1.6** 配对 **0.45.1**。

`Pattern = String | Regex` 仍接受源码字符串和完整的编译对象。`re-pattern` 返回 `Regex`，原匹配结果、空匹配、缺失值和资源生命周期保持原有合同。`Regex.handle` 从 Dynamic 收窄为 `FfiResource`，编译结果在边界进行受检解码；直接构造 Regex 的调用方须提供有效资源句柄。

编译后的句柄由原生 FFI 管理。公开的 `String | Regex` 继续由具名 union `Pattern` 表达，内部原生传输投影 `pattern-handle` 在 Calcit 0.52.0 中改用具名 union `PatternHandle`（`String | FfiResource`），移除了原先保留的 `Dynamic`（`(:open :host)`）边界，句柄仍由原生资源协议校验。

FFI IR v4 已支持表达 union 与不透明 `FfiResource`（`calcit calcit.cirru ffi export --format json --ns regex.core` 已可零诊断导出 4 个受支持定义）。本模块继续使用原有手写原生适配器管理资源 registry 与释放，正则操作仅支持 native。含 `FfiResource` 的 union 不能序列化，WASM 不支持；在 JS 上，`String` 分支仍可匹配，`FfiResource` 分支恒为 false。

API 设计: https://github.com/calcit-lang/calcit_runner.rs/discussions/116 .

### Usages

APIs:

```cirru
regex.core/re-matches |2 |\d

; "returns bool"

; "find first matched item"

regex.core/re-find |a4 |\d

regex.core/re-find-index |a1 |\d

regex.core/re-find-all |123 |\d+

regex.core/re-replace-all |1ab22c333 |\d{2} "\"X"

; |1abXcX3

regex.core/re-split |1ab22c333 |\d{2}

; [] "\"1ab" "\"c" "\"3"

regex.core/re-pattern |\d+

; "creates an automatically managed native regex resource"
```

```cirru
let
    pattern $ regex.core/re-pattern |\d+
  regex.core/re-find |a4 pattern
```

For repeated matching, the nominal compiled API avoids recompiling the pattern
and exposes typed methods. Missing matches use `Option` rather than empty-string
or `-1` sentinels:

```cirru
let
    pattern $ regex.core/compile! |\d+
  assert |finds-digit $ &= |4 $
    .find pattern |a4
    , .unwrap
  assert |missing-digit $
    .find pattern |abc
    , .none?
  assert |finds-index $ &= 1 $
    .find-index pattern |a4
    , .unwrap
  assert |finds-all $ &= ([] |1 |2) (.find-all pattern |a1b2)

; "invalid syntax stays in typed error flow"

regex.core/compile |[
```

See [Compiled regex patterns](docs/compiled-patterns.md) for choosing the
one-shot and compiled APIs, handling `Option`/`Result`, and retaining native
resource ownership safely. The page is indexed by `calcit docs read/search`.

### Portable Static Core APIs (Native / JS / WASM & WASI)

`regex.glob` 和 `regex.nfa` 为 100% 纯 Static Core 实现（零 dylib、零 JS FFI），可在 Native、JS 与 WASM/WASI 三个后端获得完全一致的线性时间语义：

#### `regex.glob`

- `glob-match?`：`*` 匹配任意字符序列（包含 `/`），`?` 匹配单个字符，支持 `[abc]`、`[a-z]`、`[!abc]` / `[^abc]` 与 `\` 转义。
- `path-glob-match?`：路径模式，`*` / `?` / `[...]` 仅匹配单个路径段（不跨 `/`），`**` 跨 `/` 匹配，`**/` 匹配零个或多个目录段。
- `glob-filter` / `path-glob-filter`：按模式过滤 `List String`。

```cirru
assert= true $ regex.glob/glob-match? |*.cirru |src/main.cirru

assert= true $ regex.glob/path-glob-match? |src/**/*.cirru |src/a/b/main.cirru

assert= false $ regex.glob/path-glob-match? |src/*.cirru |src/a/main.cirru

assert= ([] |a.cirru |b.cirru)
  regex.glob/glob-filter |*.cirru $ [] |a.cirru |readme.md |b.cirru
```

#### `regex.nfa`

基于索引 `List` 状态的线性时间 Thompson NFA 正则引擎，免疫灾难性回溯（ReDoS，如 `(a+)+b`）：

- `compile` (`Fn String (-> (Result CompiledPattern String))`)：支持字面量、`.`、`^`、`$`、`*`、`+`、`?`、`|`、`(...)`、`[a-z]` / `[abc]` / `[^...]` 与 `\d` / `\w` / `\s` / `\D` / `\W` / `\S` / 转义；非法语法返回 `Result :err`。
- `test?`、`full-match?`、`find`、`find-first`、`find-all`、`replace-first`、`replace-all`、`re-split`（因 `split` 为 Calcit 内置原语而命名为 `re-split`）以及便捷函数 `re-test?`。

```cirru
let
    digits $ .unwrap $ regex.nfa/compile |\d+
  assert= true $ regex.nfa/test? digits |abc123
  assert= true $ regex.nfa/full-match? digits |12345
  assert= |aXb34c $ regex.nfa/replace-first digits |a12b34c |X
  assert= |aXbXc $ regex.nfa/replace-all digits |a12b34c |X
  assert= ([] |a |b |c) (regex.nfa/re-split digits |a12b34c)
  assert= (Result :ok true) (regex.nfa/re-test? |foo|bar |bazbar)
```

验证三后端与 Static Core 门禁：

```bash
calcit calcit.cirru --check-only --ns regex.glob --ns regex.nfa --static-core
calcit calcit.cirru test --ns regex.glob --backend native,js,wasm --require-match
calcit calcit.cirru test --ns regex.nfa --backend native,js,wasm --require-match
```

### Portable WASI 0.3 / WIT Component（零 `build.sh` / 零 `rustc`）

本仓库在 `components/calcit-regex.wasm` 预构建了纯计算（`:capabilities $ #{} :pure`、零 WASI 导入）的便携 WIT Component，实现 `wit/regex.wit` 中的 `calcit:regex/ops@0.1.0` 接口（`is-match`、`find-first`、`find-all`、`split-all`、`replace-all`），并在 `deps.cirru` 的 `:wasi-components` 中附带 SHA-256 校验摘要，同时在 `regex.wit` 命名空间与 `generated/bindings.cirru` 中提供强类型 `defwasm-import` 绑定。

WASI 0.3 消费方无需执行 `build.sh`，也无需本地安装 `rustc`：

1. 在消费方 `deps.cirru` 中依赖 `calcit-lang/calcit-regex` 并运行 `caps`（`caps verify` 自动校验 `components/calcit-regex.wasm` 的 SHA-256 与 Component 二进制格式）。
2. 在消费方 `calcit.cirru` 的 `:modules` 中引入 `|regex/calcit.cirru`，直接导入 `regex.wit`：

```cirru.no-check
ns app.main $ :require $ regex.wit :refer (is-match find-first find-all split-all replace-all)

defn main! ()
  assert= (Result :ok true) (is-match |\d+ |abc123)
  assert=
    Result :ok $ Some |12
    find-first |\d+ |a12b34
  assert=
    Result :ok $ [] |12 |34
    find-all |\d+ |a12b34
  assert=
    Result :ok $ [] |a |b |c
    split-all |[,;]+ |a,b;c
  assert= (Result :ok |aXbXc) (replace-all |\d+ |a12b34c |X)
```

3. 使用 `calcit wasi` 自动发现 `:wasi-components` 并静态组合为单一自包含 WASI 0.3 Component（也可通过 `--compose calcit:regex/ops@0.1.0=components/calcit-regex.wasm` 显式指定），再由 Wasmtime 执行：

```bash
calcit calcit.cirru wasi -o program.wasm
wasmtime run -S p3 -W component-model-more-async-builtins=y -W component-model-async-stackful=y program.wasm
```

4. 在 Native 后端直接透明调用同一个 `regex.wit` Component（通过 `calcit_wasmtime` 自动桥接，无需 `build.sh` / `rustc`）：

```bash
CALCIT_WASI_HOST_DYLIB=/path/to/libcalcit_wasmtime.dylib calcit eval --dep ./calcit.cirru '
ns eval.demo
  :require
    regex.wit :refer $ is-match find-first
do
  println (is-match |\d+ |abc123)
  println (find-first |\d+ |a12b34)
'
```

运行双后端（WASI 0.3 组合 + Native `calcit_wasmtime` 自动桥接）回归检查：

```bash
CALCIT_WASI_HOST_DYLIB=/path/to/libcalcit_wasmtime.dylib ./scripts/check-wasi-component.sh
```

维护者可在修改 `wit/regex.wit` 或 `wasi-component/` 后运行 `./scripts/build-component.sh` 重新构建并核对 SHA-256，并使用 `calcit-bindgen import-wit wit/regex.wit --interface calcit:regex/ops@0.1.0 --ns regex.wit --out generated` 刷新参考绑定。

Compiled patterns use Calcit C-safe opaque resource v1. The dylib keeps each
`Regex` in a generation-checked registry; Calcit owns the resource lease and
releases it automatically after the final reference is dropped. No Rust
`AnyRef`, allocator-owned container, or trait object crosses the dylib boundary.

编译后的 pattern 使用 Calcit C-safe opaque resource v1。动态库通过带 generation
校验的 registry 保存 `Regex`，Calcit 在最后一个引用释放后自动回收资源；Rust
`AnyRef`、allocator-owned container 和 trait object 都不会跨越 dylib 边界。

Buffer-v1 descriptor、buffer ownership、Cirru EDN transport 与 adapter 来自
共享的 [`calcit_native_ffi`](https://github.com/calcit-lang/calcit-native-ffi)，
本仓库只维护 regex 业务逻辑和 opaque-resource registry。

Buffer-v1 descriptors, buffer ownership, Cirru EDN transport, and adapters
come from the shared
[`calcit_native_ffi`](https://github.com/calcit-lang/calcit-native-ffi). This
repository keeps only regex behavior and the opaque-resource registry.

The typed native contract can be audited without loading the dylib:

```bash
calcit calcit.cirru ffi export --format json --ns regex.core
```

该命令只读导出 Interface IR v4 的调用边界：backend、symbol、invoke 与
transport，当前 4 个 FFI 定义全部处于 `supported` 状态且零诊断。资源 registry、generation check 与最终引用自动 release 由模块和运行时
adapter 内部管理，不要求 Calcit 调用方声明 ownership/borrow 元数据。

Install to `~/.config/calcit/modules/`, compile and provide `*.{dylib,so}` file with `./build.sh`.

### Workflow

https://github.com/calcit-lang/dylib-workflow

### License

MIT

# socam

S**ource-Optimized Component Assistance Mechanism** — a native macOS assistance CLI and bridge for the Krypton + KapsuleUI stack.

`socam` gives you a fast, local-only command line for working with `'.k', '.ks' and '.krh'` sources, the krypton compiler pipeline, and the broader KapsuleUI toolkit. No network calls, no AI back-ends; everything runs against the toolchain you have on disk.

## Usage

```
socam                       Show this help
socam -h | --help           Show this help
socam version               Print version
socam explain <file.k>      Compile <file.k> to IR and print statistics
socam grep <pat> <file>     Matches lines in <file> (prefix match, no regex)
socam list [<dir>]          Enumerate .k, .ks and .krh files under <dir> (default: .)
socam gen <name>            Emit a starter module <name>.k
```

Environment variables:

```
KRYPTON_ROOT          Repo root override (first try)
KCC_FRONTEND          Absolute path to kcc-arm64 (wins over KRYPTON_ROOT)
```

Toolchain resolution order (first match wins):

1. `$KRYPTON_ROOT/compiler/macos_arm64/kcc-arm64`
2. `/usr/local/krypton/compiler/macos_arm64/kcc-arm64` (installed toolchain)
3. `<cwd>/compiler/macos_arm64/kcc-arm64` (running inside a krypton checkout)
4. `<cwd>/../krypton/compiler/macos_arm64/kcc-arm64` (sibling checkout)

## Build

```
KRYPTON_ROOT=/path/to/krypton  kcc src/bin/socam.k -o bin/socam
```

(`bin/socam` is the pre-compiled macOS arm64 CLI shipped with the kit;
`src/` is the private source tree and is not distributed.)

## Layout

```
bin/socam             Pre-compiled macOS arm64 CLI (shipped artifact)
```

`src/` is the private Krypton source tree and is not part of this public
repository. Public documentation covers the CLI surface and environment
variables above.


## Milestones 6 and 10 (v0.6.0)

* `socam repl` — interactive IPC session talking to a running bridged app. One-shot form: `socam repl dump` (also `status`, `border`, `reload`, `quit`).
* `socam new app <Name> --bridge` — scaffolds a Krypton AppKit app with a runtime bridge listening on `socam/command` (via `NSDistributedNotificationCenter`). Commands: `dump`, `status`, `border`, `reload`, `quit`.
* `socam gen menu --title=… --items=…` — NSMenu + NSMenuItem stub with optional `--keys=…`.
* `socam gen statusbar --title=… --icon=… --menu=…` — NSStatusBar + NSStatusItem scaffold.

## Bridge state verification (proof of life)

Socam's REPL communicates through `NSDistributedNotificationCenter`; the bridged app registers to receive `socam/command` and writes / responds with `/tmp/socam.reply`. Round-trip verified on the new AppKit scaffold:

```
BridgeAppDemo running (pid <yours>)
$ socam repl dump
windows=1
$ socam repl border
border-on
$ socam repl status
windows=1
$ socam repl quit
quit
```

## KryptOS Linux UI + Objective-K (source tree)

The `src/socam/` Krypton modules also provide the KryptOS Linux UI stack,
staged into images by kryptos-aarch64 (`ch35-socam.sh`):

* `geometry.k`, `layout.k`, `dirtyrect.k`, `view.k`, `scheduler.k`, `commit.k`
  — pure-Krypton scene/layout/damage/scheduler core.
* `wayland_adapter.k` — `wl*` single-window API and `kapp*`/KEvent
  multi-window API on `k:wayland` + `k:choc_linux`. Frames paint into the
  SmackSurface buffer with `k:wayland` `fb*` helpers and upload via
  `chocPresent`.
* `objk_adapter.k` — binds libobjk (`k:objk_runtime`) models to views:
  model→view text subscriptions, view→model text edits, validated action
  connections, rooted platform attachments, and ordered teardown.
  Objective-K apps use `okSessionRunWl` / `okSessionRunKApp` from this
  module instead of `wlRun`/`kappRun`.

Reference app: `src/examples/objk_counter.k` (compiler-generated
Objective-K Counter model; `--smoke` for a headless-compositor check).
Headless integration test: `src/tests/test_objk_adapter.k`.

## Status

Actively scaffolding. Nothing here is stable, but everything listed above works
against a stock krypton build.

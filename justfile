set positional-arguments
set shell := ["bash", "-euo", "pipefail", "-c"]

source := env("RUST_SOURCE", "rust")
profile := env("RUST_PROFILE", "dev")
jobs := env("JOBS", num_cpus())
# Run ./x inside the checkout so its build/ directory matches editor settings.
x := "cd " + quote(source) + " && ./x"
stage1 := source + "/build/host/stage1/bin"

default:
    @just --list

# Show the installed tools; no builds or configuration changes.
doctor:
    @command -v python3 git curl cc cmake ninja pkg-config rust-analyzer

# Point the checkout's bootstrap.toml at a workspace profile in bootstrap/.
setup:
    #!/usr/bin/env bash
    set -euo pipefail
    config={{ quote(source + "/bootstrap.toml") }}
    if [[ -e $config && ! -L $config ]]; then
      echo "$config exists and is not a workspace link; move it aside first." >&2
      exit 1
    fi
    ln -sfn "$(realpath --relative-to={{ quote(source) }} {{ quote("bootstrap/" + profile + ".toml") }})" "$config"
    readlink "$config"

# Extra arguments go to ./x build; the default builds a stage1 compiler and std.
build *args="library":
    {{ x }} build --jobs {{ quote(jobs) }} "$@"

check *args="compiler":
    {{ x }} check --jobs {{ quote(jobs) }} "$@"

# Path is relative to the checkout, e.g. tests/ui/parser.
test path *args:
    {{ x }} test --jobs {{ quote(jobs) }} "$1" "${@:2}"

fmt *args:
    {{ x }} fmt "$@"

tidy *args:
    {{ x }} test tidy "$@"

# Run a stage1 binary, e.g. `just run rustc repros/add.rs`. Build it first.
run tool *args:
    @{{ quote(stage1) }}/"$1" "${@:2}"

debug tool *args:
    #!/usr/bin/env bash
    set -euo pipefail
    if [[ $(uname -s) == Darwin ]]; then
      exec /usr/bin/xcrun lldb -- {{ quote(stage1) }}/"$1" "${@:2}"
    fi
    exec lldb -- {{ quote(stage1) }}/"$1" "${@:2}"

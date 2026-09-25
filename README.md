# rust-dev

Rust compiler workspace for Apple Silicon, Linux, and WSL2. Requires Nix with flakes enabled.

```sh
git clone https://github.com/phongndo/rust-dev.git
cd rust-dev
git clone https://github.com/phongndo/rust.git
nix develop
just doctor
just setup
just build
just test tests/ui/parser
just run rustc --edition=2024 repros/add.rs -o /tmp/add
```

`just` lists commands. `RUST_PROFILE=debug just setup` switches to full debug info.
The first build downloads the stage0 toolchain and CI LLVM; on NixOS, bootstrap patches them automatically.

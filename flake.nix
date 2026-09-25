{
  description = "Rust compiler development tools";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "x86_64-linux"
      ];
    in
    {
      formatter = systems (system: nixpkgs.legacyPackages.${system}.nixfmt);
      devShells = systems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (pkgs) lib;
          linux = pkgs.stdenv.hostPlatform.isLinux;
          libraries = with pkgs; [
            curl
            libiconv
            openssl
            zlib
          ];
        in
        {
          default = pkgs.mkShell {
            packages =
              with pkgs;
              [
                bash
                cmake
                coreutils
                curl
                fd
                gh
                git
                hyperfine
                jq
                just
                ninja
                nixd
                nixfmt
                pkg-config
                python3
                ripgrep
                rust-analyzer
              ]
              ++ lib.optionals linux [
                gdb
                lldb
                patchelf
                perf
              ];
            buildInputs = libraries;
            # Bootstrap patches downloaded stage0/CI-LLVM binaries on NixOS with
            # `nix-build '<nixpkgs>'`; resolve that to this flake's pinned nixpkgs.
            NIX_PATH = "nixpkgs=${nixpkgs}";
            # Stage0 cargo dlopens libcurl.
            LD_LIBRARY_PATH = lib.optionalString linux (
              lib.makeLibraryPath [
                pkgs.curl
                pkgs.stdenv.cc.cc.lib
              ]
            );
            SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
            # Avoid writing ICE report files into the checkout.
            RUSTC_ICE = "0";
          };
        }
      );
    };
}

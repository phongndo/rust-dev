{
  description = "Rust compiler development shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    {
      devShells = nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ] (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (pkgs) lib;
          linux = pkgs.stdenv.hostPlatform.isLinux;
          rpath = lib.optionalString linux "-Clink-arg=-Wl,-rpath,${lib.getLib pkgs.stdenv.cc.cc}/lib";
        in
        {
          # On macOS, Apple's compiler: Nix's would load rustc's libLLVM during the build.
          default = (if linux then pkgs.mkShell else pkgs.mkShellNoCC) {
            packages = [
              pkgs.cmake
              pkgs.ninja
              pkgs.pkg-config
              pkgs.python3
            ]
            ++ lib.optionals linux [
              pkgs.gdb
              pkgs.lldb
              pkgs.perf
            ];
            buildInputs = lib.optionals linux [
              pkgs.openssl
              pkgs.zlib
            ];
            # On NixOS, bootstrap patches the compilers it downloads with this nixpkgs.
            NIX_PATH = "nixpkgs=${nixpkgs}";
            # Only bootstrap reads these. An LD_LIBRARY_PATH would let the compiler it builds
            # find libstdc++ too, but breaks other programs run in the checkout, such as nix.
            RUSTFLAGS_BOOTSTRAP = rpath;
            RUSTFLAGS_NOT_BOOTSTRAP = rpath;
            SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
            # No crash report files in the checkout.
            RUSTC_ICE = "0";
          };
        }
      );
    };
}

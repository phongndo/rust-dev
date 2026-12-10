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
              pkgs.patchelf
              pkgs.perf
            ];
            buildInputs = lib.optionals linux [
              pkgs.curl
              pkgs.openssl
              pkgs.zlib
            ];
            # On NixOS, bootstrap patches the compilers it downloads with this nixpkgs.
            NIX_PATH = "nixpkgs=${nixpkgs}";
            # The downloaded cargo loads libcurl at run time.
            LD_LIBRARY_PATH = lib.optionalString linux (
              lib.makeLibraryPath [
                pkgs.curl
                pkgs.stdenv.cc.cc.lib
              ]
            );
            SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
            # No crash report files in the checkout.
            RUSTC_ICE = "0";
          };
        }
      );
    };
}

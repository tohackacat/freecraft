{
  description = "__DESCRIPTION__";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    naersk = {
      url = "github:nix-community/naersk";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, naersk, rust-overlay, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        overlays = [ (import rust-overlay) ];
        pkgs = import nixpkgs { inherit system overlays; };
        lib = pkgs.lib;

        isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
        isLinux = pkgs.stdenv.hostPlatform.isLinux;

        rust-toolchain = pkgs.rust-bin.stable.latest.default.override {
          extensions = [ "rust-src" "rust-analyzer" "clippy" "rustfmt" ];
        };

        naersk-lib = pkgs.callPackage naersk {
          cargo = rust-toolchain;
          rustc = rust-toolchain;
        };

        buildInputs = lib.optionals isLinux (with pkgs; [
          vulkan-loader
          wayland
          libxkbcommon
          libx11 libxcursor libxrandr libxi
          alsa-lib
          udev
        ]) ++ lib.optionals isDarwin (with pkgs; [
          apple-sdk
        ]);

        devBuildInputs = lib.optionals isLinux (with pkgs; [
          vulkan-headers
          vulkan-validation-layers
        ]);

        platformNativeBuildInputs = lib.optionals isLinux (with pkgs; [
          mold
        ]);

        ldLibraryPathLibs = lib.optionals isLinux (with pkgs; [
          vulkan-loader
          wayland
          libxkbcommon
          libx11 libxcursor libxrandr libxi
        ]);

        deps = {
          inherit naersk-lib rust-toolchain;
          inherit isDarwin isLinux;
          inherit buildInputs devBuildInputs platformNativeBuildInputs ldLibraryPathLibs;
          inherit (pkgs) lib stdenv pkg-config clang;
          inherit (pkgs) just cargo-watch cargo-nextest cargo-audit cargo-deny git-cliff cocogitto wgsl-analyzer;
          mkShell = pkgs.mkShell;
          runCommand = pkgs.runCommand;
          cleanSource = pkgs.lib.cleanSource;
        };
      in
      {
        packages = import ./nix/packages.nix deps;
        devShells.default = import ./nix/devshell.nix deps;
        checks = import ./nix/checks.nix deps;
      }
    );
}

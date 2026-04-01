{ mkShell, lib, rust-toolchain, pkg-config, clang,
  buildInputs, devBuildInputs, platformNativeBuildInputs, ldLibraryPathLibs,
  just, cargo-watch, cargo-nextest, cargo-audit, cargo-deny, git-cliff, cocogitto, wgsl-analyzer, ... }:

mkShell {
  nativeBuildInputs = [
    rust-toolchain
    pkg-config
    clang
    just
    cargo-watch
    cargo-nextest
    cargo-audit
    cargo-deny
    git-cliff
    cocogitto
    wgsl-analyzer
  ] ++ platformNativeBuildInputs;

  buildInputs = buildInputs ++ devBuildInputs;

  env = {
    RUSTFLAGS = "-D warnings";
  };

  LD_LIBRARY_PATH = lib.makeLibraryPath ldLibraryPathLibs;

  shellHook = ''
    echo "dev shell (graphics)"
    echo "  rust  $(rustc --version | cut -d' ' -f2)"
    echo "  just  $(just --version | cut -d' ' -f2)"
  '';
}

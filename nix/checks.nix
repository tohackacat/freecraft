{ naersk-lib, rust-toolchain, runCommand, cleanSource, pkg-config, buildInputs, ... }:

let
  src = cleanSource ./..;
  nativeBuildInputs' = [ pkg-config ];
in
{
  tests = naersk-lib.buildPackage {
    inherit src;
    nativeBuildInputs = nativeBuildInputs';
    inherit buildInputs;
    doCheck = true;
  };

  clippy = naersk-lib.buildPackage {
    inherit src;
    nativeBuildInputs = nativeBuildInputs';
    inherit buildInputs;
    mode = "clippy";
  };

  fmt = runCommand "fmt-check" {
    nativeBuildInputs = [ rust-toolchain ];
  } ''
    cd ${src}
    cargo fmt --all --check
    touch $out
  '';
}

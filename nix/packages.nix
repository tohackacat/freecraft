{ naersk-lib, cleanSource, pkg-config, buildInputs, ... }:

{
  default = naersk-lib.buildPackage {
    src = cleanSource ./..;
    nativeBuildInputs = [ pkg-config ];
    inherit buildInputs;
  };
}

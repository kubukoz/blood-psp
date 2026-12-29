{ lib, stdenvNoCC, blood, wabt, pspdev }:

stdenvNoCC.mkDerivation {
  pname = "hemo";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [ ../package.blood ../game ../psp ../Makefile ];
  };

  nativeBuildInputs = [ blood wabt pspdev ];
  BLOOD_OFFLINE = "1";
  preBuild = "export HOME=$TMPDIR";
  doCheck = true;
  checkPhase = "blood test";
  # Laid out like a memory stick: copy `PSP` to the root of a real one.
  installPhase = "install -Dm644 build/EBOOT.PBP $out/PSP/GAME/HEMO/EBOOT.PBP";
  dontFixup = true;

  meta.platforms = [ "aarch64-darwin" ];
}

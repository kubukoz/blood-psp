# PPSSPP's official macOS build; nixpkgs only packages it for Linux.
{ lib, stdenvNoCC, fetchurl, _7zz, makeWrapper }:

stdenvNoCC.mkDerivation {
  pname = "ppsspp";
  version = "2.0.2";

  src = fetchurl {
    url = "https://www.ppsspp.org/files/2_0_2/PPSSPP_macOS.dmg";
    hash = "sha256-fKIvjqHEaMpihkQe5rcmqgYKS+VLMMo2Bku26KaM0IA=";
  };

  nativeBuildInputs = [ _7zz makeWrapper ];
  unpackPhase = ''
    7zz x -snld $src
  '';
  sourceRoot = ".";

  dontConfigure = true;
  dontBuild = true;
  # Anything that rewrites the binary would break its code signature.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications $out/bin
    cp -R "$(find . -maxdepth 3 -name '*.app' -print -quit)" $out/Applications/PPSSPP.app
    exe=$(find $out/Applications/PPSSPP.app/Contents/MacOS -type f | head -1)
    chmod +x "$exe"
    makeWrapper "$exe" $out/bin/ppsspp
    runHook postInstall
  '';

  meta = {
    description = "PSP emulator";
    homepage = "https://www.ppsspp.org";
    license = lib.licenses.gpl2Plus;
    platforms = [ "aarch64-darwin" ];
    mainProgram = "ppsspp";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}

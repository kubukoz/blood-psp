# PSPLINK: runs and debugs homebrew on a real PSP over USB. The host tools and the PSP's side must come
# from the same release, so these replace the older host tools in pspdev.
{ lib, stdenv, fetchFromGitHub, fetchurl, unzip, pkg-config, libusb1, readline, pspdev }:

stdenv.mkDerivation (finalAttrs: {
  pname = "psplink";
  version = "4.0.1";

  src = fetchFromGitHub {
    owner = "pspdev";
    repo = "psplinkusb";
    tag = "v${finalAttrs.version}";
    hash = "sha256-6DkyJrdsfmEzuchywL3tdG/186f47Wlxl8ISYiq9Ee0=";
  };
  pspSide = fetchurl {
    url = "https://github.com/pspdev/psplinkusb/releases/download/v${finalAttrs.version}/psplink.zip";
    hash = "sha256-1/eV/8u4NoZ1+swONfjkA86UF+CdJjgUzSD9269o7Os=";
  };

  nativeBuildInputs = [ pkg-config unzip ];
  buildInputs = [ libusb1 readline ];
  buildPhase = ''
    runHook preBuild
    make -C usbhostfs_pc
    make -C pspsh PSPSDK_CTRL_DIR=${pspdev}/psp/sdk/include
    runHook postBuild
  '';

  # `share/psplink` goes to PSP/GAME on the memory stick.
  installPhase = ''
    runHook preInstall
    install -Dt $out/bin usbhostfs_pc/usbhostfs_pc pspsh/pspsh
    mkdir -p $out/share
    unzip $pspSide -d $out/share
    runHook postInstall
  '';

  meta = {
    description = "Runs and debugs PSP homebrew over USB";
    homepage = "https://github.com/pspdev/psplinkusb";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.unix;
  };
})

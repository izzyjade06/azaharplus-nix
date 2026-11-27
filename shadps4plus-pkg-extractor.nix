# ShadPs4Plus PKG Extractor: standalone command-line PS4 .pkg extractor
# (code that used to live in shadPS4). Wraps the upstream AppImage.
# It is a plain command-line program (no Qt, no GUI).
{
  lib,
  appimageTools,
  fetchurl,
}:
let
  pname = "shadps4plus-pkg-extractor";
  version = "1.1";
  src = fetchurl {
    url = "https://github.com/AzaharPlus/shadPS4Plus/releases/download/PKG_EXTRACTOR_1_1/ShadPs4Plus-PkgExtractor-1.1-linux.AppImage";
    hash = "sha256-s2C8aRqj2JBxqnByJBVfbq3jSNMUz3eYrFUOMcEae8w=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  # Upstream's desktop entry opens a terminal; %f added so a .pkg file can be
  # opened with it from a file manager (it extracts next to the .pkg file).
  extraInstallCommands = ''
    ln -s ${pname} $out/bin/pkg_extractor
    install -Dm444 ${contents}/ShadPs4Plus.PkgExtractor.desktop \
      $out/share/applications/${pname}.desktop
    substituteInPlace $out/share/applications/${pname}.desktop \
      --replace-fail 'Exec=pkg_extractor' 'Exec=${pname} %f' \
      --replace-fail 'Icon=icon' 'Icon=${pname}'
    install -Dm444 ${contents}/icon.png $out/share/pixmaps/${pname}.png
  '';

  meta = {
    description = "Standalone PS4 PKG extractor based on code that used to be in shadPS4";
    homepage = "https://github.com/AzaharPlus/shadPS4Plus";
    changelog = "https://github.com/AzaharPlus/shadPS4Plus/releases/tag/PKG_EXTRACTOR_1_1";
    license = lib.licenses.gpl2Only;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
  };
}

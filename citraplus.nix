# CitraPlus: Citra (PabloMK7 fork) with CTGP-7 support restored.
# Upstream ships only AppImages (inside a zip), wrapped here.
{
  lib,
  appimageTools,
  fetchzip,
  symlinkJoin,
}:
let
  version = "1.0";
  dist = fetchzip {
    url = "https://github.com/AzaharPlus/CitraPlus/releases/download/CITRAPLUS_1_0/citraplus-1.0-linux.zip";
    hash = "sha256-zPixoPvCfglytiJNNe4rasift8u3QCB7Zyl8Kypn18k=";
  };

  meta = {
    description = "Citra 3DS emulator fork (PabloMK7) with CTGP-7 support restored";
    homepage = "https://github.com/AzaharPlus/CitraPlus";
    changelog = "https://github.com/AzaharPlus/CitraPlus/releases/tag/CITRAPLUS_1_0";
    license = lib.licenses.gpl2Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
  };

  qtSrc = "${dist}/citra-qt.AppImage";
  contents = appimageTools.extract {
    pname = "citraplus";
    inherit version;
    src = qtSrc;
  };

  qt = appimageTools.wrapType2 {
    pname = "citraplus";
    inherit version;
    src = qtSrc;
    # Libraries the AppImage expects from the host system.
    extraPkgs = pkgs: [ pkgs.libgpg-error ];
    extraInstallCommands = ''
      for d in ${contents}/*.desktop ${contents}/usr/share/applications/*.desktop; do
        [ -f "$d" ] || continue
        install -Dm444 "$d" $out/share/applications/citraplus.desktop
        substituteInPlace $out/share/applications/citraplus.desktop \
          --replace-quiet 'Exec=citra-qt' 'Exec=citraplus' \
          --replace-quiet 'Name=Citra' 'Name=CitraPlus' \
          --replace-quiet 'Icon=citra' 'Icon=citraplus'
        break
      done
      for s in 16 22 24 32 48 64 128 256 512 scalable; do
        for f in ${contents}/usr/share/icons/hicolor/$s*/apps/citra.*; do
          [ -f "$f" ] || continue
          ext=''${f##*.}
          install -Dm444 "$f" $out/share/icons/hicolor/$(basename $(dirname $(dirname "$f")))/apps/citraplus.$ext
        done
      done
      if [ ! -d $out/share/icons ]; then
        install -Dm444 ${dist}/dist/citra.png $out/share/icons/hicolor/512x512/apps/citraplus.png
      fi
    '';
    meta = meta // { mainProgram = "citraplus"; };
  };

  cli = appimageTools.wrapType2 {
    pname = "citraplus-cli";
    inherit version;
    src = "${dist}/citra.AppImage";
    meta = meta // { mainProgram = "citraplus-cli"; };
  };

  room = appimageTools.wrapType2 {
    pname = "citraplus-room";
    inherit version;
    src = "${dist}/citra-room.AppImage";
    meta = meta // { mainProgram = "citraplus-room"; };
  };
in
symlinkJoin {
  pname = "citraplus";
  inherit version;
  paths = [ qt cli room ];
  postBuild = ''
    install -Dm444 ${dist}/scripting/citra.py $out/share/citraplus/scripting/citra.py
  '';
  meta = meta // { mainProgram = "citraplus"; };
}

# AzaharPlus: a fork of the Azahar 3DS emulator, built from source by
# reusing the nixpkgs azahar recipe and changing what differs.
{
  lib,
  azahar,
  fetchFromGitHub,
  ffmpeg_7-headless,
}:
azahar.overrideAttrs (
  finalAttrs: old: {
    pname = "azaharplus";
    version = "2126.2-A";

    src = fetchFromGitHub {
      owner = "AzaharPlus";
      repo = "AzaharPlus";
      tag = "AZAHAR_PLUS_2126_2_A";
      # Same approach as nixpkgs azahar: only the submodules that are not
      # replaced by system libraries (USE_SYSTEM_LIBS). AzaharPlus also
      # needs libzip, which it always builds from its submodule.
      postCheckout = ''
        git -C "$out/externals" submodule update --init \
          teakra zstd discord-rpc spirv-headers spirv-tools sirit xxHash \
          faad2/faad2 lodepng/lodepng dds-ktx nihstro libzip \
          "$out/dist/compatibility_list"
        echo "2126.2-A" > "$out/GIT-TAG"
        git -C "$out" rev-parse HEAD > "$out/GIT-COMMIT"
      '';
      hash = "sha256-h1Kr1GrGMKzsTEBXGFYwb0vjDzM0O6fxXYbIp3DzxoU=";
    };

    # nixpkgs' only patch (quartzcore.patch) is for macOS and its context
    # no longer matches AzaharPlus; this flake is x86_64-linux only.
    patches = [ ];

    # AzaharPlus requires FFmpeg 7 (libavutil 59) instead of FFmpeg 6.
    buildInputs = map (
      p: if (p.pname or "") == "ffmpeg-headless" then ffmpeg_7-headless else p
    ) old.buildInputs;

    # The bundled libzip finds a system zstd and then asks for a
    # zstd::libzstd_static target that does not exist. Upstream's own builds
    # have no system zstd, so libzip is built without zstd there as well;
    # do the same here.
    postPatch = old.postPatch + ''
      substituteInPlace externals/CMakeLists.txt \
        --replace-fail "add_subdirectory(libzip EXCLUDE_FROM_ALL)" \
          'set(ENABLE_ZSTD OFF CACHE BOOL "" FORCE)
      add_subdirectory(libzip EXCLUDE_FROM_ALL)'
    '';

    # AzaharPlus renamed ENABLE_DISCORD_RPC to USE_DISCORD_PRESENCE.
    cmakeFlags = old.cmakeFlags ++ [
      (lib.cmakeBool "USE_DISCORD_PRESENCE" true)
    ];

    # The binary stays "azahar" (upstream's name); also offer "azaharplus".
    postInstall = (old.postInstall or "") + ''
      ln -s azahar $out/bin/azaharplus
    '';

    meta = old.meta // {
      description = "Fork of the Azahar 3DS emulator with extra features";
      homepage = "https://github.com/AzaharPlus/AzaharPlus";
      changelog = "https://github.com/AzaharPlus/AzaharPlus/releases/tag/AZAHAR_PLUS_2126_2_A";
      license = lib.licenses.gpl3Only;
      maintainers = [ ];
      mainProgram = "azahar";
      platforms = [ "x86_64-linux" ];
    };
  }
)

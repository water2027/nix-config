{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  ninja,
  pkg-config,
  wireplumber,
  libportal,
  xdg-desktop-portal,
  libsForQt5,
  opencv4WithoutCuda,
  pipewire,
  libxdamage,
  libxrandr,
  libx11,
  libxext,
  symlinkJoin,
  wemeet,
}:
let
  # Keep nixpkgs' hook revision, fixing only its PipeWire loop ownership.
  screenshareHook = stdenv.mkDerivation {
    pname = "wemeet-wayland-screenshare";
    version = "0-unstable-2025-05-31-loop-fix";

    src = fetchFromGitHub {
      owner = "xuwd1";
      repo = "wemeet-wayland-screenshare";
      rev = "7f338966e162612b09d838512b11af5901414d05";
      hash = "sha256-UtPcgEa+9KrF4CblC8D4oClvVJs+a5DWtwH/fD7puVs=";
      fetchSubmodules = true;
    };

    patches = [ ./loop-lifecycle.patch ];
    nativeBuildInputs = [ cmake ninja pkg-config ];
    buildInputs = [
      wireplumber
      libportal
      xdg-desktop-portal
      libsForQt5.qtwayland
      opencv4WithoutCuda
      pipewire
      libxdamage
      libxrandr
      libx11
    ];
    dontWrapQtApps = true;

    postBuild = ''
      $CXX -std=c++17 ${./lifecycle-test.cpp} -I.. $(pkg-config --cflags opencv4) \
        $(pkg-config --cflags --libs gio-2.0 libportal libpipewire-0.3) \
        -L. -lhook -Wl,-rpath,$PWD -o lifecycle-test
    '';
    doCheck = true;
    checkPhase = ''
      runHook preCheck
      LD_LIBRARY_PATH=${lib.makeLibraryPath [ libxdamage libxext opencv4WithoutCuda ]} \
        timeout 5s ./lifecycle-test
      runHook postCheck
    '';

    meta = {
      description = "WeMeet Wayland screenshare hook with balanced PipeWire loop ownership";
      homepage = "https://github.com/xuwd1/wemeet-wayland-screenshare";
      license = lib.licenses.mit;
      platforms = lib.platforms.linux;
    };
  };
in
symlinkJoin {
  name = "${wemeet.name}-screenshare-fixed";
  paths = [ wemeet ];
  postBuild = ''
    for launcher in wemeet wemeet-xwayland; do
      # Replace the symlink before editing so the upstream package stays intact.
      cp --remove-destination ${wemeet}/bin/$launcher "$out/bin/$launcher"
      sed -i -E \
        's@/nix/store/[a-z0-9]+-wemeet-wayland-screenshare-[^/:;]+/lib/wemeet/libhook\.so@${screenshareHook}/lib/wemeet/libhook.so@g' \
        "$out/bin/$launcher"
      # Fail when an upstream wrapper change makes this workaround obsolete.
      grep -Fq '${screenshareHook}/lib/wemeet/libhook.so' "$out/bin/$launcher"
    done
  '';
  inherit (wemeet) meta;
  passthru = { inherit screenshareHook; };
}

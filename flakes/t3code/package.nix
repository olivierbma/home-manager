{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  glib,
  gtk3,
  libGL,
  libgbm,
  libsecret,
  libxkbcommon,
  nspr,
  nss,
  pango,
  systemd,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
}:
let
  release = builtins.fromJSON (builtins.readFile ./release.json);
  asset = release.assets.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation {
  pname = "t3code-bin";
  inherit (release) version;
  src = fetchurl {
    url = "https://github.com/pingdotgg/t3code/releases/download/${release.tag}/${asset.name}";
    inherit (asset) hash;
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];
  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    glib
    gtk3
    libGL
    libgbm
    libsecret
    libxkbcommon
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemd
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
  ];

  # Electron and native Node modules also load these libraries with dlopen.
  runtimeDependencies = [
    (lib.getLib libsecret)
    (lib.getLib libGL)
  ];
  # Nix uses the GNU prebuilds. Keep upstream's unused musl alternatives;
  # autoPatchelf skips foreign-architecture prebuilds automatically.
  autoPatchelfIgnoreMissingDeps = [
    "libc.musl-${stdenv.hostPlatform.parsed.cpu.name}.so.1"
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb -x "$src" .
    runHook postUnpack
  '';
  dontBuild = true;
  # Preserve the bundled Electron binary and native modules.
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/t3code" "$out/bin" "$out/share"
    cp -a opt/*/. "$out/lib/t3code/"
    cp -a usr/share/icons usr/share/applications usr/share/metainfo "$out/share/"

    # Nix owns upgrades. Do not let electron-updater invoke the Debian installer.
    rm "$out/lib/t3code/resources/app-update.yml"
    echo nix > "$out/lib/t3code/resources/package-type"

    makeWrapper "$out/lib/t3code/t3code" "$out/bin/t3code-desktop" \
      --unset ELECTRON_RUN_AS_NODE \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          stdenv.cc.cc.lib
          libsecret
          libGL
        ]
      }
    makeWrapper "$out/lib/t3code/t3code" "$out/bin/t3" \
      --set ELECTRON_RUN_AS_NODE 1 \
      --set T3CODE_CLI_PATH "$out/bin/t3" \
      --add-flags "$out/lib/t3code/resources/app.asar/apps/server/dist/bin.mjs" \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          stdenv.cc.cc.lib
          libsecret
          libGL
        ]
      }

    # Match Electron's Wayland app_id so docks can resolve the running window.
    # Use an absolute icon path to avoid stale/missing icon-theme caches.
    mv "$out/share/applications/t3code.desktop" \
      "$out/share/applications/com.t3tools.T3Code.desktop"
    substituteInPlace "$out/share/applications/com.t3tools.T3Code.desktop" \
      --replace-fail 'Exec="/opt/T3 Code (Nightly)/t3code"' "Exec=$out/bin/t3code-desktop" \
      --replace-fail 'Icon=t3code' "Icon=$out/share/icons/hicolor/256x256/apps/t3code.png"
    # Newer releases already use this class; normalize either upstream value.
    sed -i 's/^StartupWMClass=.*/StartupWMClass=com.t3tools.T3Code/' \
      "$out/share/applications/com.t3tools.T3Code.desktop"
    runHook postInstall
  '';

  meta = {
    description = "T3 Code nightly desktop app and bundled t3 CLI (official binaries)";
    homepage = "https://github.com/pingdotgg/t3code";
    changelog = "https://github.com/pingdotgg/t3code/releases/tag/${release.tag}";
    license = lib.licenses.mit;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "t3code-desktop";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}

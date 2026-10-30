{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  glibc,
  installShellFiles,
  versionCheckHook,
}:
let
  release = builtins.fromJSON (builtins.readFile ./release.json);
  asset = release.assets.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation {
  pname = "codex-bin";
  inherit (release) version;

  src = fetchurl {
    url = "https://github.com/openai/codex/releases/download/${release.tag}/${asset.name}";
    inherit (asset) hash;
  };
  sourceRoot = ".";

  nativeBuildInputs = [
    autoPatchelfHook
    installShellFiles
  ];
  # The CLI and execution helpers are static musl binaries. Only the bundled
  # voice runtime needs the Nix glibc loader and library paths.
  buildInputs = [ glibc ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out"
    # Keep the upstream layout: Codex discovers its helpers, ripgrep, sandbox,
    # and voice runtime relative to the executable and codex-package.json.
    cp -a bin codex-package.json codex-path codex-resources "$out/"
    installShellCompletion --cmd codex \
      --bash <("$out/bin/codex" completion bash) \
      --fish <("$out/bin/codex" completion fish) \
      --zsh <("$out/bin/codex" completion zsh)
    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];
  versionCheckProgram = "${placeholder "out"}/bin/codex";

  meta = {
    description = "Codex CLI and runtime helpers from official pre-built releases";
    homepage = "https://github.com/openai/codex";
    changelog = "https://github.com/openai/codex/releases/tag/${release.tag}";
    license = lib.licenses.asl20;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "codex";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}

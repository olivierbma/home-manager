{
  lib,
  pkgs,
  t3code,
  ...
}:
let
  package = t3code.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  home.packages = [ package ];

  # Supersede the handler left behind by the previous AppImage installation.
  xdg.dataFile."applications/com.t3tools.T3Code.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=T3 Code (Nightly)
    Exec=${package}/bin/t3code-desktop %U
    Icon=${package}/share/icons/hicolor/256x256/apps/t3code.png
    Terminal=false
    Categories=Development;
    MimeType=x-scheme-handler/t3code;x-scheme-handler/t3code-dev;
    StartupWMClass=com.t3tools.T3Code
  '';
  # Keep the user's mutable MIME preferences. Managing xdg.mimeApps would
  # replace the whole file, including unrelated browser/editor associations.
  home.activation.t3codeProtocolHandlers =
    lib.hm.dag.entryAfter
      [
        "installPackages"
        "linkGeneration"
      ]
      ''
        run ${pkgs.xdg-utils}/bin/xdg-mime default com.t3tools.T3Code.desktop x-scheme-handler/t3code
        run ${pkgs.xdg-utils}/bin/xdg-mime default com.t3tools.T3Code.desktop x-scheme-handler/t3code-dev
      '';
}

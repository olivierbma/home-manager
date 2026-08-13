{ config, pkgs, pkgs-unstable, pkgs-kache, autolith, openconnect-sso, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;
  # The packaged node-pty prebuild needs libstdc++ when loaded by Electron.
  t3code = pkgs-unstable.symlinkJoin {
    name = "t3code-${pkgs-unstable.t3code.version}-desktop-fixed";
    paths = [ pkgs-unstable.t3code ];
    nativeBuildInputs = [ pkgs-unstable.makeBinaryWrapper ];
    postBuild = ''
      rm "$out/bin/t3code-desktop"
      makeWrapper ${pkgs-unstable.t3code}/bin/t3code-desktop "$out/bin/t3code-desktop" \
        --unset ELECTRON_RUN_AS_NODE \
        --prefix LD_LIBRARY_PATH : ${pkgs-unstable.lib.makeLibraryPath [ pkgs-unstable.stdenv.cc.cc.lib ]}
    '';
    meta = pkgs-unstable.t3code.meta;
  };
in
{
  imports = [
    ./modules/jujutsu.nix
    ./modules/nushell.nix
  ];
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "olivier";
  home.homeDirectory = "/home/olivier";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.

  targets.genericLinux.enable = true;

  home.pointerCursor = {
    enable = true;
    name = "Yaru";
    package = pkgs.yaru-theme;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      name = "Yaru-dark";
      package = pkgs.yaru-theme;
    };
    cursorTheme = {
      name = "Yaru";
      package = pkgs.yaru-theme;
      size = 24;
    };
  };

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello
    ripgrep
    ast-grep
    fzf
    fd
    neovim
    typst
    uv
    watchexec
    sioyek
    tio
    ghidra
    cargo-binstall
    tree-sitter
    zellij
    ccache
    mold
    tokei
    luajit
    lldb
    neocmakelsp
    pandoc
    silicon
    autolith.packages.${system}.default
    openconnect-sso.packages.${system}.openconnect-sso
    orca-slicer
    nixd
    calibre
    zotero
    blender
    discord
    sioyek
    zed-editor
    dbeaver-bin
    niri
    jetbrains.idea
    obs-studio
    winetricks
    ] ++ [
    pkgs-unstable.codex
    pkgs-unstable.devenv
    pkgs-unstable.vivaldi
    pkgs-unstable.shikane
    pkgs-unstable.vscode
    pkgs-kache.kache
    pkgs-unstable.dms-shell
    pkgs-unstable.quickshell
    pkgs-unstable.bottles
    t3code
  ];

  # Replace the AppImage's protocol handler with the Home Manager installation.
  xdg.dataFile."applications/com.t3tools.T3Code.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=T3 Code (Alpha)
    Exec=${t3code}/bin/t3code-desktop %U
    Icon=t3code
    Terminal=false
    NoDisplay=true
    MimeType=x-scheme-handler/t3code;
    StartupWMClass=com.t3tools.T3Code
  '';

  services.emacs = {
    enable = true;
    package = pkgs-unstable.emacs31-gtk3;
    startWithUserSession = "graphical";
    socketActivation.enable = true;
  };
  services.gpg-agent = {
    enable = true;
    enableSshSupport = true;
    enableNushellIntegration = true;
    pinentry.package = pkgs.pinentry-gnome3;
};

  programs = {
    emacs = {
      enable = true;
      package = pkgs-unstable.emacs31-gtk3;
    };
    carapace = {
      enable = true;
      enableNushellIntegration = true;
    };

    # # Enable when I will be in home-manager
    # devenv = {
    #   package = pkgs-unstable.devenv;
    #   enable = true;
    #   enableNushellIntegration = true;
    # };
    mise = {
      enable = true;
      package = pkgs-unstable.mise;
      # Generate activation at shell startup in modules/nushell.nix so mise
      # captures the user's PATH rather than the Nix build environment's PATH.
      enableNushellIntegration = false;
    };
    ghostty = {
      enable = true;
      package = pkgs.ghostty;
      systemd.enable = false;
    };
  };

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  home.sessionVariables = {
    EDITOR = "emacs";
    XCURSOR_SIZE = "24";
    XCURSOR_THEME = "Yaru";
  };

  home.sessionPath = [
    "$HOME/.nix-profile/bin"
    "$HOME/.local/share/nvim/mason/bin"
  ];

  systemd.user.sessionVariables = {
    XCURSOR_SIZE = "24";
    XCURSOR_THEME = "Yaru";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}

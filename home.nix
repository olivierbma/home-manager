{ config, pkgs, pkgs-unstable, pkgs-kache, autolith, openconnect-sso, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;
  unitMask = config.lib.file.mkOutOfStoreSymlink "/dev/null";
  quickshell = pkgs-unstable.quickshell.override {
    # Use Fedora's Polkit helper for the Dux Shell authentication dialog.
    polkit = pkgs-unstable.polkit.overrideAttrs (old: {
      postPatch = old.postPatch + ''
        substituteInPlace src/polkitagent/polkitagentsession.c \
          --replace-fail /run/wrappers/bin/ /usr/lib/polkit-1/
      '';
    });
  };
in
{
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

  # Fedora 45 supplies oo7 and its PAM module. The older RPM can still
  # advertise Secret Service and start through its enabled user units.
  xdg.dataFile."dbus-1/services/org.freedesktop.secrets.service".text = ''
    [D-BUS Service]
    Name=org.freedesktop.secrets
    Exec=/bin/false
    SystemdService=oo7-daemon.service
  '';
  xdg.configFile."systemd/user/gnome-keyring-daemon.service".source = unitMask;
  xdg.configFile."systemd/user/gnome-keyring-daemon.socket".source = unitMask;
  # The user manager can outlive logout. Release the bus name before oo7 starts.
  xdg.configFile."systemd/user/oo7-daemon.service.d/legacy-keyring.conf".text = ''
    [Unit]
    Conflicts=gnome-keyring-daemon.service gnome-keyring-daemon.socket
    After=gnome-keyring-daemon.service gnome-keyring-daemon.socket
  '';
  xdg.configFile."xdg-desktop-portal/niri-portals.conf".text = ''
    [preferred]
    default=gnome;gtk;
    org.freedesktop.impl.portal.Access=gtk;
    org.freedesktop.impl.portal.Notification=gtk;
    org.freedesktop.impl.portal.Secret=oo7-portal;
  '';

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
    blender
    discord
    sioyek
    zed-editor
    dbeaver-bin
    niri
    jetbrains.idea
    obs-studio
    duckdb
    wireshark
    ] ++ [
    pkgs-unstable.devenv
    pkgs-unstable.vivaldi
    pkgs-unstable.shikane
    pkgs-unstable.vscode
    pkgs-kache.kache
    pkgs-unstable.dux-shell
    quickshell
    pkgs-unstable.bottles
    pkgs-unstable.noctalia
    pkgs-unstable.zotero
  ];

  services.emacs = {
    enable = true;
    package = pkgs-unstable.emacs31-pgtk;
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
      package = pkgs-unstable.emacs31-pgtk;
    };
    carapace = {
      enable = true;
      enableNushellIntegration = true;
      package = pkgs-unstable.carapace;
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

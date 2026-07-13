{ config, pkgs, ... }:

{
  imports = [
    ./modules/jujutsu.nix
    ./modules/nushell.nix
  ];
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "obmartinez";
  home.homeDirectory = "/home/obmartinez";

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
    name = "Yaru";
    package = pkgs.yaru-theme;
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  gtk = {
    enable = true;
    cursorTheme = {
      name = "Yaru";
      package = pkgs.yaru-theme;
      size = 24;
    };
  };

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello
    pkgs.ripgrep
    pkgs.ast-grep
    pkgs.fzf
    pkgs.fd
    pkgs.neovim
    pkgs.typst
    pkgs.uv
    pkgs.watchexec
    pkgs.sioyek
    pkgs.tio
    pkgs.ghidra
    pkgs.cargo-binstall
    pkgs.tree-sitter
    pkgs.zellij
    pkgs.ccache
    pkgs.mold
    pkgs.tokei
    pkgs.luajit
    pkgs.mise
    pkgs.lldb

  ];

  services.emacs = {
    enable = true;
    package = pkgs.emacs30-gtk3;
    startWithUserSession = "graphical";
    socketActivation.enable = true;
  };

  programs = {
    emacs = {
      enable = true;
      package = pkgs.emacs30-gtk3;
    };
    carapace = {
      enable = true;
      enableNushellIntegration = true;
    };
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableNushellIntegration = true;
    };
    mise = {
      enable = true;
      enableNushellIntegration = true;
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
    # ".config/nushell/env.nu".source = ./nushell/env.nu;
    # ".config/nushell/config.nu".source = ./nushell/config.nu;
    # ".config/nushell/mise.nu".source = ./nushell/mise.nu;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  home.sessionVariables = {
    # EDITOR = "emacs";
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

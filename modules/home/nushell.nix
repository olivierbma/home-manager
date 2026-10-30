{ config, pkgs-unstable, ... }:
{
  programs.nushell = {
    enable = true;
    package = pkgs-unstable.nushell;
    settings = {

      show_banner = false;
      completions.algorithm = "prefix";
    };
    shellAliases = {
      eclient = "emacsclient -c";
      zen = "flatpak run app.zen_browser.zen";
      fopen = "xdg-open";
    };
    environmentVariables = {
      EDITOR = "emacsclient -c";
      SHELL = "${pkgs-unstable.nushell}/bin/nu";
      CARAPACE_BRIDGES = "bash";
      CARAPACE_MATCH = "1";
    };
    extraEnv = ''
      $env.PATH = (
        $env.PATH 
        | split row (char esep) 
        | prepend [
            $"($env.HOME)/.nix-profile/bin"
            "/nix/var/nix/profiles/default/bin"
          ]
        | uniq
      )

      # mise embeds the current PATH in its activation script.
      let mise_path = $nu.default-config-dir | path join mise.nu
      ^${config.programs.mise.package}/bin/mise activate nu | save --force $mise_path
    '';
    extraConfig = ''
      use ($nu.default-config-dir | path join mise.nu)
    '';
  };
}

{ pkgs, ... }:
{
  programs.nushell = {
    enable = true;
    package = pkgs.nushell;
    settings = {

      show_banner = false;
      completions.algorithm = "fuzzy";
    };
    shellAliases = {
      eclient = "emacsclient -c";
    };
    environmentVariables = {
      EDITOR = "nvim";
    };
    extraEnv = ''
      $env.PATH = (
        $env.PATH 
        | split row (char esep) 
        | append [
            $"($env.HOME)/.nix-profile/bin"
            "/nix/var/nix/profiles/default/bin"
          ]
        | uniq
      )
    '';
  };
}

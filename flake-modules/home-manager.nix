{ inputs, ... }:
{
  imports = [ inputs.home-manager.flakeModules.home-manager ];

  flake.homeConfigurations.olivier = inputs.home-manager.lib.homeManagerConfiguration {
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config.allowUnfree = true;
    };
    extraSpecialArgs = {
      inherit (inputs) autolith openconnect-sso t3code;
      pkgs-unstable = import inputs.nixpkgs-unstable {
        system = "x86_64-linux";
        config = {
          allowUnfree = true;
          # Zotero's runtime in nixpkgs-unstable uses prebuilt Firefox ESR 140 (EOL 2026-10-13).
          permittedInsecurePackages = [
            "firefox-esr-140-bin-unwrapped-140.17.0esr"
          ];
        };
      };
      pkgs-kache = import inputs.nixpkgs-kache {
        system = "x86_64-linux";
        config.allowUnfree = true;
      };
    };
    modules = [
      ../home.nix
      (inputs.import-tree ../modules/home)
    ];
  };
}

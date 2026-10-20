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
        config.allowUnfree = true;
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

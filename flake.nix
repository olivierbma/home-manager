{
  description = "Olivier's Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Keep kache and its build dependencies fixed across channel updates.
    # To upgrade, replace this revision, then run `nix flake lock`.
    nixpkgs-kache.url = "github:NixOS/nixpkgs/fe13242281a67641c0102cdb1087f0ebe586c7df";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    autolith = {
      # 0.49.0 pins a Clinedi revision that lacks an exported symbol Autolith
      # imports. Keep the last known-good revision until upstream fixes the pin.
      url = "github:luciusmagn/autolith/e71e012023cc85a79e93460c1ed73b4dcf4d76ea";
    };

    # Maintained fork with working current flake/poetry2nix packaging.
    openconnect-sso.url = "github:active-group/openconnect-sso";
  };

  outputs = { nixpkgs, nixpkgs-unstable, nixpkgs-kache, home-manager, autolith, openconnect-sso, ... }:
    let
      system = "x86_64-linux";
      mkPkgs = source: import source {
        inherit system;
        config.allowUnfree = true;
      };
      pkgs = mkPkgs nixpkgs;
      pkgs-unstable = mkPkgs nixpkgs-unstable;
      pkgs-kache = mkPkgs nixpkgs-kache;
    in
    {
      homeConfigurations.olivier = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit autolith openconnect-sso pkgs-unstable pkgs-kache;
        };
        modules = [ ./home.nix ];
      };
    };
}

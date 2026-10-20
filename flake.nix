{
  description = "Olivier's Home Manager configuration";

  inputs = {
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    import-tree.url = "github:denful/import-tree";

    t3code = {
      url = "path:./flakes/t3code";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.flake-parts.follows = "flake-parts";
    };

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

  outputs =
    inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./flake-modules);
}

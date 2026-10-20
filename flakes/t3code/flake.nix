{
  description = "Official T3 Code nightly desktop release and bundled CLI for Linux";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      perSystem = { pkgs, ... }: {
        packages = rec {
          t3code = pkgs.callPackage ./package.nix { };
          default = t3code;
        };
        apps = {
          default = {
            type = "app";
            meta.description = "Launch the T3 Code nightly desktop app";
            program = "${inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/t3code-desktop";
          };
          t3 = {
            type = "app";
            meta.description = "Run the bundled T3 Code CLI";
            program = "${inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/t3";
          };
        };
      };
    };
}

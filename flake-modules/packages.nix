{ inputs, ... }:
{
  systems = [ "x86_64-linux" ];
  perSystem = { pkgs, system, ... }: {
    packages.codex = pkgs.callPackage ../packages/codex { };
    packages.t3code = inputs.t3code.packages.${system}.default;
    formatter = pkgs.nixfmt;
  };
}

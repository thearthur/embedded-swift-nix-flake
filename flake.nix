{
  description = "Embedded Swift Blinky — reproducible ESP32-C6 dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in {
        # Phase 0 baseline: empty devshell. Swift snapshot + ESP-IDF + riscv GCC
        # land here in Phase 2 (layered: nixpkgs-esp-dev overlay first, then FODs).
        devShells.default = pkgs.mkShellNoCC {
          packages = [ ];
          shellHook = ''
            echo "blinky devshell — Phase 0 baseline (empty). Target: ESP32-C6."
          '';
        };

        # CI baseline: proves `nix flake check` is green on an empty environment.
        checks.baseline = pkgs.runCommand "baseline" { } ''
          echo "baseline ok" > "$out"
        '';
      });
}

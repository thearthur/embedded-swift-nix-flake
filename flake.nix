{
  description = "Embedded Swift Blinky — reproducible ESP32-C6 dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    # Phase 2 layer 1: community-packaged ESP-IDF + riscv toolchain as Nix
    # derivations (esp-idf-esp32c6, esp-idf-riscv). Replaced by hand-pinned
    # FODs in Phase 4 for the bit-repro payload.
    nixpkgs-esp-dev.url = "github:mirrexagon/nixpkgs-esp-dev";
  };

  outputs = { self, nixpkgs, flake-utils, nixpkgs-esp-dev }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        espShells = nixpkgs-esp-dev.devShells.${system} or { };
      in {
        # Phase 2 step 1: ESP-IDF for esp32c6. Reuses nixpkgs-esp-dev's shell so
        # its shellHook (IDF_PATH, IDF python env, export.sh) is intact. Swift
        # embedded snapshot layers on top in step 2 via overrideAttrs.
        devShells.default = espShells.esp32c6-idf or (pkgs.mkShellNoCC {
          shellHook = ''echo "nixpkgs-esp-dev has no esp32c6-idf shell for ${system}"'';
        });

        # CI baseline: proves `nix flake check` is green on an empty environment.
        checks.baseline = pkgs.runCommand "baseline" { } ''
          echo "baseline ok" > "$out"
        '';
      });
}

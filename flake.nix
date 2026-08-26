# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Arthur Ulfeldt.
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
    # x86_64-linux only, on purpose: the Swift toolchain is the prebuilt
    # x86_64 ubuntu22.04 tarball patched with autoPatchelfHook (Linux-only).
    # Advertising other systems would hand out devShells that cannot build.
    flake-utils.lib.eachSystem [ "x86_64-linux" ] (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        espShells = nixpkgs-esp-dev.devShells.${system} or { };

        # Phase 2 layer 2: official swift.org toolchain pinned as a fixed-output
        # derivation. nixpkgs `swift` is 5.10.1 (no Embedded); Embedded Swift
        # needs 6.1+. Prebuilt ubuntu tarball => autoPatchelfHook for NixOS/FHS.
        # This is the repro payload: version + hash pinned, no network at build.
        swiftVersion = "6.3.3";
        swift-embedded = pkgs.stdenv.mkDerivation {
          pname = "swift-embedded";
          version = swiftVersion;

          src = pkgs.fetchurl {
            url = "https://download.swift.org/swift-${swiftVersion}-release/ubuntu2204/swift-${swiftVersion}-RELEASE/swift-${swiftVersion}-RELEASE-ubuntu22.04.tar.gz";
            hash = "sha256-LDrXrXSrcknULxcu47QLyKcpiTAQtKM4S6JvPGHjUAg=";
          };

          nativeBuildInputs = [ pkgs.autoPatchelfHook ];
          buildInputs = with pkgs; [
            stdenv.cc.cc.lib # libstdc++
            zlib
            libxml2
            ncurses # libtinfo for the repl/tools
            libedit
            sqlite
            curl
            python3 # libpython for lldb/sourcekit
            libuuid
          ];
          # Long tail of optional deps (lldb plugins, sourcekit) may not resolve;
          # swiftc/swift-frontend/clang are what we need. Don't fail on the rest.
          autoPatchelfIgnoreMissingDeps = true;

          dontConfigure = true;
          dontBuild = true;

          installPhase = ''
            runHook preInstall
            mkdir -p "$out"
            cp -r usr/* "$out/"
            runHook postInstall
          '';

          meta.description = "Embedded Swift ${swiftVersion} toolchain (swift.org, patched for NixOS)";
        };

        # Compose: ESP-IDF esp32c6 shell + swiftc on PATH.
        espShell = espShells.esp32c6-idf or null;
        devShell =
          if espShell == null then
            pkgs.mkShellNoCC {
              shellHook = ''echo "nixpkgs-esp-dev has no esp32c6-idf shell for ${system}"'';
            }
          else
            espShell.overrideAttrs (old: {
              nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ swift-embedded ];
              shellHook = (old.shellHook or "") + ''
                echo "swiftc: $(command -v swiftc)"
              '';
            });
      in {
        packages.swift-embedded = swift-embedded;

        devShells.default = devShell;

        # CI baseline: proves `nix flake check` is green on an empty environment.
        checks.baseline = pkgs.runCommand "baseline" { } ''
          echo "baseline ok" > "$out"
        '';
      });
}

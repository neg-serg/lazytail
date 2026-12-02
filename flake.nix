{
  description = "lazytail — a fast terminal log viewer with live filtering, follow mode and MCP";

  # The host flake (/etc/nixos) consumes `package.nix` through `final.callPackage` against its own
  # package set, so this pin decides only what `nix build` and `nix flake check` do in this
  # repository. It copies the host's rev, which keeps those builds on the same package set the
  # system runs.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/113c61690ba6e41a3ad5d24e97c0e34f87667543";

  outputs =
    {
      self,
      nixpkgs,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (
        _system: pkgs: rec {
          default = pkgs.callPackage ./package.nix { };
          lazytail = default;
        }
      );

      checks = forAllSystems (
        system: pkgs:
        let
          version = (pkgs.lib.importTOML ./Cargo.toml).package.version;
        in
        {
          # Builds the viewer; the suite is off by design (see package.nix).
          build = self.packages.${system}.default;

          # The CLI surface, not the terminal: `--version` has to agree with the manifest and the
          # MCP entry point has to stay advertised. Both answer before the TUI takes the tty, so
          # the check runs in the sandbox.
          cli =
            pkgs.runCommand "lazytail-cli-check"
              {
                nativeBuildInputs = [ pkgs.gnugrep ];
              }
              ''
                test "$(${self.packages.${system}.default}/bin/lazytail --version)" = "lazytail ${version}"

                help="$(${self.packages.${system}.default}/bin/lazytail --help)"
                grep -F -- "--mcp" <<< "$help" > /dev/null

                touch "$out"
              '';
        }
      );

      devShells = forAllSystems (
        _system: pkgs: {
          default = pkgs.mkShell {
            packages = with pkgs; [
              cargo
              rustc
              clippy
              rustfmt
              rust-analyzer
            ];
          };
        }
      );

      formatter = forAllSystems (_system: pkgs: pkgs.nixfmt);
    };
}

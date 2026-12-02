##
# Package: lazytail
# Purpose: the terminal log viewer this fork builds — live filtering, follow mode, tabs and the
#   MCP server that lets an agent drive the viewer.
#
# Owned by this fork: the host flake (/etc/nixos) calls this file through `final.callPackage`
#   against its own package set, so the binary builds against the same nixpkgs the running system
#   uses.
#
# Why a fork at all (and what it carries on top of upstream v0.10.0):
#
#   keymap   configurable key bindings from `keys:` in lazytail.yaml — the `?` overlay renders the
#            live chords, plus ctrl+d/u half-page scrolling and the F/h aliases. Upstream's ROADMAP
#            still lists "Keybindings config via lazytail.yaml" as open; drop this commit only after
#            it lands there.
#   stream   flush a partial batch of a live pipe after 100 ms of silence. Otherwise
#            `sudo dmesg -w | lazytail`, `journalctl -f` and the teardown scratchpad tab stay empty
#            until 10 000 lines pile up.
#   config   load renderer presets from the global config as well (project presets shadow them by
#            name) and compile them in `lazytail config validate`/`show`.
#
# The fork also carries the post-v0.10.0 upstream commits, so the revision — not a version suffix —
# says which tree this is. The manifest keeps the upstream version: `lazytail --version` prints it.
#
# The default feature set includes the MCP server (tokio + rmcp), which is what makes the viewer
# drivable from an agent, while `self_update` stays off — it would pull rustls/ring for an updater
# that Nix replaces anyway.
{
  lib,
  rustPlatform,
}:

rustPlatform.buildRustPackage {
  pname = "lazytail";
  version = (lib.importTOML ./Cargo.toml).package.version;

  src = ./.;

  cargoHash = "sha256-ZGt+iGeAqHF9ZQEyKjHwmmgCku4hFJnzeI65WzQDoSo=";

  # Kept off: the in-tree tests compile and pass (772 passed, 57 ignored on 2026-11-03), but the
  # watcher tests sleep on wall-clock time and flake inside the build sandbox. `cargo test` is run
  # by hand before a push that bumps the source.
  doCheck = false;

  meta = {
    description = "Terminal log viewer with live filtering, follow mode and an MCP server";
    homepage = "https://github.com/raaymax/lazytail";
    license = lib.licenses.mit;
    mainProgram = "lazytail";
    platforms = lib.platforms.unix;
  };
}

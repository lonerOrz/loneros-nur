{ fetchFromGitHub }:

let
  lock = builtins.fromJSON (builtins.readFile ../flake.lock);

  source =
    name:
    let
      locked = lock.nodes.${lock.nodes.root.inputs.${name}}.locked;
    in
    fetchFromGitHub {
      inherit (locked) owner repo rev;
      sha256 = locked.narHash;
    };

  rustOverlay = source "rust-overlay";
  nixpak = source "nixpak";
in
[
  (import rustOverlay)

  (final: prev: {
    nixpakApp = import ../lib/nixpak-apps {
      nixpak = {
        lib.nixpak = import (nixpak + "/modules");
      };
      lib = final.lib;
      pkgs = final;
    };
  })
]

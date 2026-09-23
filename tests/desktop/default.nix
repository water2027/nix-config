{ root ? ../.. }:
let
  flake = builtins.getFlake (toString root);
  lib = flake.inputs.nixpkgs.lib;
  resolve = import ../../modules/desktop/composition/resolve.nix { inherit lib; };
  failures = (import ./resolve.nix { inherit lib resolve; }) ++ (import ./bindings.nix { inherit lib; }) ++ (import ./services.nix { inherit lib; });
in if failures == [] then { inherit failures; } else throw (builtins.toJSON failures)

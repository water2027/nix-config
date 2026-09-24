{
  root ? ../..,
}:
let
  flake = builtins.getFlake (toString root);
  lib = flake.inputs.nixpkgs.lib;
  resolve = import ../../modules/desktop/composition/resolve.nix { inherit lib; };
  failures =
    (import ./resolve.nix { inherit lib resolve; })
    ++ (import ./bindings.nix { inherit lib; })
    ++ (import ./services.nix { inherit lib; })
    ++ (import ./components.nix { inherit lib flake; })
    ++ (import ./shells.nix { inherit lib resolve flake; })
    ++ (import ./waybar.nix { inherit lib flake; });
in
if failures == [ ] then { inherit failures; } else throw (builtins.toJSON failures)

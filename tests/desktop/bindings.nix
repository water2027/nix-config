{ lib }:
let
  normalize = import ../../modules/desktop/composition/bindings.nix { inherit lib; };
  actions."terminal.open" = [ "/bin/example" "a b" "it's" "$HOME" ];
  b = { modifiers = [ "Mod" ]; key = "Q"; action = "terminal.open"; };
  run = overrides: normalize { inherit actions overrides; nativeActions = {}; defaults.terminal = b; };
  normalized = (run {}).bindings;
  niri = import ../../modules/desktop/niri/adapter.nix { inherit lib; pkgs = {}; };
in lib.runTests {
  testDisabledBinding = { expr = (run { terminal = null; }).bindings; expected = {}; };
  testMissingAction = { expr = (run { terminal = b // { action = "missing"; }; }).errors != []; expected = true; };
  testDuplicate = { expr = (run { other = b // { key = "q"; }; }).errors != []; expected = true; };
  testModifierOrder = { expr = (run { a = b // { modifiers = [ "Mod" "Shift" ]; }; z = b // { modifiers = [ "Shift" "Mod" ]; }; }).errors != []; expected = true; };
  testMissingDefault = { expr = (normalize { defaults.terminal = b; overrides = {}; actions = {}; nativeActions = {}; }).bindings; expected = {}; };
  testArgv = { expr = (niri.renderBindings { bindings = normalized; inherit actions; nativeActions = {}; })."Mod+Q".spawn; expected = [ "/bin/example" "a b" "it's" "$HOME" ]; };
}

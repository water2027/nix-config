{ lib }:
{
  defaults,
  overrides,
  actions,
  nativeActions,
}:
let
  available = name: builtins.hasAttr name actions || builtins.hasAttr name nativeActions;
  selected = lib.filterAttrs (_: b: b != null) (
    (lib.filterAttrs (_: b: available b.action) defaults) // overrides
  );
  bindings = lib.mapAttrs (
    _: b:
    {
      modifiers = [ ];
      repeat = false;
      allowWhenLocked = false;
      trigger = "press";
      mouse = false;
      allowInhibiting = true;
    }
    // b
  ) selected;
  signature =
    b:
    builtins.toJSON [
      (lib.sort builtins.lessThan (lib.unique (map (m: if m == "Super" then "Mod" else m) b.modifiers)))
      (lib.toLower b.key)
      b.trigger
    ];
  signatures = map signature (builtins.attrValues bindings);
in
{
  inherit bindings;
  errors = lib.concatLists (
    lib.mapAttrsToList (
      id: b:
      lib.optional (!(available b.action)) "binding ${id}: unknown action ${b.action}"
      ++ lib.optional (b.key == "") "binding ${id}: empty key"
      ++ lib.optional (
        lib.count (s: s == signature b) signatures > 1
      ) "binding ${id}: duplicate key chord"
    ) bindings
  );
}

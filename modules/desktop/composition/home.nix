{
  config,
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  cfg = osConfig.my.desktop;
  wms = import ./wms.nix;
  registry = import ./registry.nix;
  resolved = (import ./resolve.nix { inherit lib; }) {
    inherit registry;
    presets = import ../presets;
    inherit (cfg) profiles sessions;
  };
  valid =
    resolved.errors == [ ]
    && lib.all (wm: builtins.hasAttr wm wms) (builtins.attrNames resolved.sessions);
  adapters = lib.mapAttrs (_: d: import d.adapter { inherit lib pkgs; }) wms;
  normalize = import ./bindings.nix { inherit lib; };
  mkServices = import ./services.nix { inherit lib; };
  runtime = lib.mapAttrs (
    session: selection:
    let
      adapter = adapters.${session};
      exports = lib.genAttrs selection.components (
        id:
        config.my.desktopRuntime.components.${id} {
          inherit session actions;
          inherit (adapter) sessionActions;
          settings = selection.componentSettings.${id} or { };
        }
      );
      selectedActions = lib.mapAttrsToList (
        id: component:
        lib.filterAttrs (
          name: _:
          let
            capability = builtins.head (lib.splitString "." name);
          in
          (selection.providers.${capability} or null) == id
          || (capability == "panel" && builtins.elem id selection.panels)
        ) (component.actions or { })
      ) exports;
      actions = lib.mergeAttrsList selectedActions;
      normalized = normalize {
        defaults = import ../bindings/applications.nix // (import wms.${session}.bindings { inherit lib; });
        overrides = cfg.bindings // selection.bindings;
        inherit actions;
        inherit (adapter) nativeActions;
      };
      errors =
        normalized.errors
        ++ adapter.bindingErrors normalized.bindings
        ++ lib.concatLists (
          lib.mapAttrsToList (
            name: argv:
            lib.optional (
              !(
                builtins.isList argv
                && argv != [ ]
                && lib.all builtins.isString argv
                && lib.hasPrefix "/" (builtins.head argv)
              )
            ) "${session}: action ${name} must be a non-empty argv with an absolute executable"
          ) actions
        );
    in
    {
      inherit actions errors;
      services = mkServices {
        inherit session adapter;
        components = exports;
      };
      bindings = adapter.renderBindings {
        inherit actions;
        bindings = if errors == [ ] then normalized.bindings else { };
        inherit (adapter) nativeActions;
      };
    }
  ) (if valid then resolved.sessions else { });

in
{
  imports = [
    ./runtime-options.nix
    ../components
  ]
  ++ map (d: d.home) (builtins.attrValues wms);
  config = lib.mkMerge (
    [
      {
        my.desktopRuntime = {
          inherit adapters;
          sessions = runtime;
          usedComponents = if valid then resolved.usedComponents else [ ];
        };
        assertions = map (message: {
          assertion = false;
          inherit message;
        }) (resolved.errors ++ lib.concatMap (r: r.errors) (builtins.attrValues runtime));
        systemd.user.services = lib.mergeAttrsList (map (r: r.services) (builtins.attrValues runtime));
      }
    ]
    ++ lib.mapAttrsToList (session: result: adapters.${session}.applyBindings result.bindings) runtime
  );
}

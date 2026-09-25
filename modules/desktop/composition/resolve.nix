{ lib }:
{
  registry,
  presets,
  profiles,
  sessions,
}:
let
  enabled = lib.filterAttrs (_: s: s.enable or false) sessions;
  resolveSession =
    wm: session:
    let
      profile = profiles.${session.profile} or { };
      presetName = profile.preset or null;
      preset = if presetName == null then { } else presets.${presetName} or { };
      # Native capabilities are fallbacks; explicit providers (including null) win.
      defaults = lib.mergeAttrsList (
        lib.mapAttrsToList (
          id: meta:
          lib.optionalAttrs (builtins.elem wm (meta.defaultForWms or [ ])) (
            lib.genAttrs meta.capabilities (_: id)
          )
        ) registry
      );
      providers = defaults // (preset.providers or { }) // (profile.providers or { });
      panels = if (profile.panels or null) == null then preset.panels or [ ] else profile.panels;
      components = lib.unique (lib.filter (v: v != null) (builtins.attrValues providers) ++ panels);
      settings = lib.recursiveUpdate (preset.componentSettings or { }) (profile.componentSettings or { });
      known = lib.filter (id: builtins.hasAttr id registry) components;
      providerErrors = lib.concatLists (
        lib.mapAttrsToList (
          cap: id:
          lib.optional (
            id != null && builtins.hasAttr id registry && !(builtins.elem cap registry.${id}.capabilities)
          ) "${wm}: component ${toString id} does not provide ${cap}"
        ) providers
      );
      componentErrors = lib.concatMap (
        id:
        let
          meta = registry.${id};
        in
        lib.optional (
          (meta.supportedWms or null) != null && !(builtins.elem wm meta.supportedWms)
        ) "${wm}: component ${id} is unsupported"
        ++ lib.optional (
          (meta.requiresPanel or false) && !(builtins.elem id panels)
        ) "${wm}: ${id} requires its integrated panel"
        ++ lib.concatMap (
          cap:
          lib.optional (
            (providers.${cap} or null) != id
          ) "${wm}: ${id}.${cap} cannot be disabled or replaced in this version"
        ) (meta.requiredCapabilities or [ ])
        ++ lib.concatMap (
          cap:
          lib.optional (
            (providers.${cap} or null) == null
          ) "${wm}: component ${id} requires a ${cap} provider"
        ) (meta.requires or [ ])
        ++ lib.optional (
          (settings.${id} or { }) != { } && !(meta.configurable or false)
        ) "${wm}: component ${id} does not accept componentSettings"
        ++ lib.optional (
          !((meta.validSettings or (_: true)) (settings.${id} or { }))
        ) "${wm}: invalid settings for component ${id}"
      ) known;
      resources = lib.concatMap (id: registry.${id}.exclusiveResources or [ ]) known;
      duplicates = lib.filter (r: lib.count (x: x == r) resources > 1) (lib.unique resources);
    in
    {
      inherit providers panels components;
      componentSettings = settings;
      bindings = session.bindings or { };
      errors =
        lib.optional (
          !(builtins.hasAttr session.profile profiles)
        ) "${wm}: unknown profile ${session.profile}"
        ++ lib.optional (
          presetName != null && !(builtins.hasAttr presetName presets)
        ) "${wm}: unknown preset ${toString presetName}"
        ++ map (id: "${wm}: unknown component ${id}") (lib.subtractLists known components)
        ++ lib.concatMap (
          id:
          lib.optional (!(builtins.elem "panel" registry.${id}.capabilities)) "${wm}: ${id} is not a panel"
        ) (lib.intersectLists known panels)
        ++ providerErrors
        ++ componentErrors
        ++ map (r: "${wm}: multiple components own ${r}") duplicates;
    };
  resolved = lib.mapAttrs resolveSession enabled;
  usedComponents = lib.unique (lib.concatMap (s: s.components) (builtins.attrValues resolved));
  globalErrors = lib.concatMap (
    id:
    let
      users = lib.filter (s: builtins.elem id s.components) (builtins.attrValues resolved);
      configurations = lib.unique (map (s: s.componentSettings.${id} or { }) users);
    in
    lib.optional (
      builtins.length configurations > 1 && !(registry.${id}.perSessionSettings or false)
    ) "${id}: incompatible shared settings across sessions"
  ) (lib.filter (id: builtins.hasAttr id registry) usedComponents);
in
{
  sessions = lib.mapAttrs (_: s: builtins.removeAttrs s [ "errors" ]) resolved;
  inherit usedComponents;
  errors = lib.concatMap (s: s.errors) (builtins.attrValues resolved) ++ globalErrors;
}

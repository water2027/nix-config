{ lib }:
{
  session,
  adapter,
  components,
}:
lib.mergeAttrsList (
  lib.mapAttrsToList (
    component: value:
    lib.mapAttrs' (
      name: service:
      let
        unit = dependency: "desktop-${session}-${component}-${dependency}.service";
      in
      lib.nameValuePair "desktop-${session}-${component}-${name}" {
        Unit = {
          Description = "${component} ${name} for ${session}";
          PartOf = [ adapter.anchor ];
          BindsTo = [ adapter.anchor ];
          # Niri sends READY after importing its environment. Hyprland imports
          # before starting its target; After that target would create a cycle.
          After =
            lib.optional (adapter.anchorKind == "service") adapter.anchor ++ map unit (service.after or [ ]);
          Requires = map unit (service.requires or [ ]);
        };
        Service = service.serviceConfig;
        Install.WantedBy = [ adapter.anchor ];
      }
    ) (value.services or { })
  ) components
)

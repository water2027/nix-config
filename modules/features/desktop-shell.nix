{
  config,
  lib,
  username,
  system,
  inputs,
  ...
}:
let
  desktops = [
    "niri"
    "hyprland"
  ];
  uses =
    shell:
    lib.any (
      desktop: config.my.desktop.${desktop}.enable && config.my.desktop.${desktop}.shell == shell
    ) desktops;
in
{
  options.my.desktop = lib.genAttrs desktops (desktop: {
    shell = lib.mkOption {
      type = lib.types.enum [
        "none"
        "dms"
        "noctalia"
      ];
      default = "none";
      description = "Shell for the ${desktop} session; none keeps the standalone desktop components.";
    };
  });

  config = lib.optionalAttrs (lib.hasSuffix "-linux" system) {
    security.pam.services.dankshell = lib.mkIf (uses "dms") { };
    home-manager.users.${username}.imports = [
      ../desktop/common/shell/home.nix
    ]
    ++ lib.optionals (uses "dms") [
      inputs.dms.homeModules.dank-material-shell
      ../desktop/common/dms/home.nix
    ];
  };
}

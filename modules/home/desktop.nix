{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  used = id: builtins.elem id config.my.desktopRuntime.usedComponents;
  thunar = config.my.desktop.thunar;
in
{
  imports = [
    ../desktop/composition/options.nix
    inputs.dms.homeModules.dank-material-shell
    ../desktop/composition/home.nix
  ];

  options.my.desktop.hostCommands = lib.genAttrs [ "hyprctl" "niri" ] (
    command:
    lib.mkOption {
      type = lib.types.strMatching "/.*";
      default = "/usr/bin/${command}";
      description = "Absolute path to the ${command} executable installed by the host distribution.";
    }
  );

  options.my.desktop.thunar = {
    enable = lib.mkEnableOption "Thunar with archives and personal MIME defaults";
    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.thunar.override {
        thunarPlugins = with pkgs; [
          thunar-archive-plugin
          thunar-volman
          thunar-media-tags-plugin
        ];
      };
      description = "Thunar package used by standalone Home Manager and desktop actions.";
    };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !thunar.enable || pkgs.stdenv.hostPlatform.isLinux;
          message = "my.desktop.thunar.enable requires Linux.";
        }
      ];
    }
    (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      # The host owns compositors, XWayland, portals and compositor session units.
      wayland.windowManager.hyprland = {
        package = null;
        portalPackage = null;
      };
      wayland.windowManager.niri = {
        package = null;
        systemd.enable = false;
        checkConfig = false;
        xwaylandSatellitePackage = null;
      };
      my.apps.kitty.enable = lib.mkIf (used "kitty") (lib.mkDefault true);
      my.desktop.thunar.enable = lib.mkIf (used "thunar") (lib.mkDefault true);
      home.sessionVariables = lib.mkIf (config.my.desktopRuntime.sessions != { }) {
        NIXOS_OZONE_WL = "1";
      };
      home.packages = lib.mkIf thunar.enable [
        thunar.package
        pkgs.file-roller
      ];
      xdg.mimeApps = lib.mkIf thunar.enable {
        enable = true;
        defaultApplications = {
          "inode/directory" = lib.mkDefault "thunar.desktop";
          "application/x-directory" = lib.mkDefault "thunar.desktop";
        };
      };
    })
  ];
}

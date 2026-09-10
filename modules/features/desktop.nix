let
  feature = import ./feature.nix;
  hyprlandAccessory =
    name: description: home:
    feature {
      inherit name description home;
      platforms = [ "linux" ];
      nixos = { config, ... }: {
        assertions = [
          {
            assertion = config.my.desktop.hyprland.enable;
            message = "my.${name}.enable uses the Hyprland session; enable my.desktop.hyprland.enable as well.";
          }
        ];
      };
    };
in
{
  imports = [
    (feature {
      name = "desktop.niri";
      description = "the niri scrollable tiling desktop session";
      platforms = [ "linux" ];
      nixos = args: import ../desktop/niri/system.nix args;
      home = _: [ ../desktop/niri/home.nix ];
    })
    (feature {
      name = "desktop.dms";
      description = "Dank Material Shell for the niri session";
      platforms = [ "linux" ];
      nixos = { config, ... }: {
        assertions = [
          {
            assertion = config.my.desktop.niri.enable;
            message = "my.desktop.dms requires my.desktop.niri.enable.";
          }
        ];
        security.pam.services.dankshell = { };
      };
      home = { inputs, ... }: [
        inputs.dms.homeModules.dank-material-shell
        ../desktop/common/dms/home.nix
      ];
    })
    (feature {
      name = "desktop.hyprland";
      description = "the Hyprland desktop session";
      platforms = [ "linux" ];
      nixos =
        { pkgs, lib, ... }@args:
        lib.mkMerge [
          (import ../desktop/hyprland/system.nix args)
          {
            programs.hyprland.enable = true;
            programs.hyprlock.enable = true;
            services.xserver.enable = true;
            services.dbus.enable = true;
            xdg.portal.enable = true;
            hardware.graphics = {
              enable = true;
              enable32Bit = lib.mkDefault pkgs.stdenv.hostPlatform.isx86_64;
            };
            services.displayManager.defaultSession = lib.mkDefault "hyprland";
            environment.sessionVariables.NIXOS_OZONE_WL = "1";
          }
        ];
      home = _: [
        ../desktop/hyprland/home.nix
        { wayland.windowManager.hyprland.enable = true; }
      ];
    })
    (feature {
      name = "desktop.xfce";
      description = "the XFCE desktop session";
      platforms = [ "linux" ];
      nixos =
        { lib, ... }@args:
        lib.mkMerge [
          (import ../desktop/xfce/system.nix args)
          { services.xserver.enable = true; }
        ];
      home = _: [ ../desktop/xfce/home.nix ];
    })
    (feature {
      name = "desktop.sddm";
      description = "the SDDM graphical login manager";
      platforms = [ "linux" ];
      nixos = { pkgs, ... }: {
        services.displayManager.sddm.enable = true;
        services.xserver.excludePackages = [ pkgs.xterm ];
      };
    })
    (feature {
      name = "desktop.silentSDDM";
      description = "the SilentSDDM Silvia theme";
      platforms = [ "linux" ];
      nixos = { config, lib, ... }: {
        my.desktop.sddm.enable = lib.mkDefault true;
        assertions = [
          {
            assertion = config.my.desktop.sddm.enable;
            message = "my.desktop.silentSDDM requires my.desktop.sddm.enable.";
          }
        ];
        programs.silentSDDM = {
          enable = true;
          theme = lib.mkDefault "silvia";
        };
      };
    })
    (hyprlandAccessory "desktop.waybar" "the Waybar panel" (_: [
      ../desktop/common/waybar/home.nix
      { programs.waybar.enable = true; }
    ]))
    (hyprlandAccessory "desktop.wayle" "the Wayle panel" (_: [ ../desktop/common/wayle/home.nix ]))
    (hyprlandAccessory "desktop.wallpaper" "awww wallpapers and wallpaper picker" (_: [
      ../desktop/common/awww/home.nix
    ]))
    (hyprlandAccessory "desktop.wlogout" "the wlogout power menu" (_: [
      ../desktop/common/wlogout/home.nix
      { programs.wlogout.enable = true; }
    ]))
    (feature {
      name = "desktop.fcitx";
      description = "Fcitx5 with Rime Ice";
      platforms = [ "linux" ];
      home = _: [
        ../desktop/common/fcitx/home.nix
        { i18n.inputMethod.enable = true; }
      ];
    })
    (feature {
      name = "desktop.theme";
      description = "the Colloid dark GTK theme and Papirus icons";
      platforms = [ "linux" ];
      nixos = _: { programs.dconf.enable = true; };
      home = _: [
        ../themes/gtk/tokyo-night.nix
        { gtk.enable = true; }
      ];
    })
    (feature {
      name = "desktop.cursor";
      description = "Nordzy cursors";
      platforms = [ "linux" ];
      nixos = { pkgs, lib, ... }: {
        environment.systemPackages = [ pkgs.nordzy-cursor-theme ];
        services.displayManager.sddm.settings.Theme = {
          CursorTheme = lib.mkDefault "Nordzy-cursors";
          CursorSize = lib.mkDefault 24;
        };
      };
      home = { pkgs, lib, ... }: [
        {
          home.pointerCursor = {
            enable = true;
            name = lib.mkDefault "Nordzy-cursors";
            package = lib.mkDefault pkgs.nordzy-cursor-theme;
            size = lib.mkDefault 24;
            gtk.enable = true;
            x11.enable = true;
          };
        }
      ];
    })
    (feature {
      name = "desktop.thunar";
      description = "Thunar with archives, mounts and thumbnails";
      platforms = [ "linux" ];
      nixos =
        { lib, ... }@args:
        lib.mkMerge [
          (import ../nixos/programs/thunar.nix args)
          {
            programs.thunar.enable = true;
            services.gvfs.enable = true;
            services.tumbler.enable = true;
          }
        ];
      home = { lib, ... }: [
        {
          xdg.mimeApps = {
            enable = true;
            defaultApplications = {
              "inode/directory" = lib.mkDefault "thunar.desktop";
              "application/x-directory" = lib.mkDefault "thunar.desktop";
            };
          };
        }
      ];
    })
    (feature {
      name = "fonts.maple";
      description = "Maple Mono NF CN fonts";
      nixos = { pkgs, username, ... }: {
        home-manager.users.${username}.home.packages = [ pkgs.maple-mono.NF-CN ];
      };
      darwin = { pkgs, ... }: { fonts.packages = [ pkgs.maple-mono.NF-CN ]; };
    })
    (feature {
      name = "fonts.cjk";
      description = "Noto CJK fonts and personal fontconfig preferences";
      platforms = [ "linux" ];
      nixos = { pkgs, ... }: {
        fonts.packages = with pkgs; [
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-cjk-serif
        ];
      };
      home = _: [ ../home/fonts.nix ];
    })
    (feature {
      name = "apps.media";
      description = "mpv and FFmpeg";
      shared = { pkgs, ... }: {
        environment.systemPackages = [
          pkgs.mpv
          pkgs.ffmpeg
        ];
      };
    })
  ];
}

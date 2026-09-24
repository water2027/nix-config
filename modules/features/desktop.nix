let
  feature = import ./feature.nix;
in
{
  imports = [
    ../desktop/composition/system.nix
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

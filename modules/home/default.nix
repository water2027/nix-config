let
  feature = import ./feature.nix;
in
{
  imports = [
    ./apps
    ./editors.nix
    ./desktop.nix
    ./identity.nix
    (feature {
      name = "home.baseTools";
      description = "base CLI tools, archives and secret-editing utilities";
      settings = { pkgs, lib, ... }: {
        home.packages =
          (import ../system/packages.nix { inherit pkgs; }).environment.systemPackages
          ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.unrar ];
      };
    })
    (feature {
      name = "network.wireguardTools";
      description = "WireGuard command-line tools (host manages interfaces)";
      linuxOnly = true;
      settings = { pkgs, ... }: { home.packages = [ pkgs.wireguard-tools ]; };
    })
    (feature {
      name = "editors.emacs";
      description = "Emacs and its personal configuration";
      modules = [
        ./program-settings/emacs/packages.nix
        ./program-settings/emacs/init.nix
      ];
      settings = { pkgs, lib, ... }: {
        programs.emacs = {
          enable = true;
          package = lib.mkDefault (if pkgs.stdenv.hostPlatform.isLinux then pkgs.emacs-pgtk else pkgs.emacs);
        };
      };
    })
    (feature {
      name = "editors.vscode";
      description = "VS Code and its extension profiles";
      modules = [ ./program-settings/vscode.nix ];
      settings = _: { programs.vscode.enable = true; };
    })
    (feature {
      name = "shell.zsh";
      description = "Zsh with personal configuration";
      modules = [ ../shell/zsh.nix ];
      settings = { pkgs, lib, ... }: {
        programs.zsh = {
          enable = true;
          # Standalone Linux uses the host distribution's shell.
          package = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (lib.mkDefault null);
        };
      };
    })
    (feature {
      name = "shell.fzf";
      description = "fzf shell integration";
      settings = _: { programs.fzf.enable = true; };
    })
    (feature {
      name = "shell.starship";
      description = "the Starship prompt";
      settings = _: { programs.starship.enable = true; };
    })
    (feature {
      name = "shell.zoxide";
      description = "zoxide directory navigation";
      settings = _: { programs.zoxide.enable = true; };
    })
    (feature {
      name = "development.node";
      description = "fnm and pnpm for Node development";
      modules = [ ./node.nix ];
    })
    (feature {
      name = "development.python";
      description = "Python 3";
      settings = { pkgs, ... }: { home.packages = [ pkgs.python3 ]; };
    })
    (feature {
      name = "development.nil";
      description = "the nil Nix language server";
      settings = { pkgs, ... }: { home.packages = [ pkgs.nil ]; };
    })
    (feature {
      name = "development.direnv";
      description = "direnv with nix-direnv";
      modules = [ ./program-settings/direnv.nix ];
      settings = _: { programs.direnv.enable = true; };
    })
    (feature {
      name = "home.tools";
      description = "personal command-line tools and aliases";
      modules = [ ./common.nix ];
    })
    (feature {
      name = "home.manager";
      description = "the Home Manager command-line program";
      settings = _: { programs.home-manager.enable = true; };
    })
    (feature {
      name = "home.xdg";
      description = "explicit XDG user directories";
      linuxOnly = true;
      modules = [ ./xdg-user-dirs.nix ];
    })
    (feature {
      name = "fonts.maple";
      description = "Maple Mono NF CN fonts";
      settings = { pkgs, ... }: {
        home.packages = [ pkgs.maple-mono.NF-CN ];
        fonts.fontconfig.enable = true;
      };
    })
    (feature {
      name = "fonts.cjk";
      description = "Noto CJK fonts and personal fontconfig preferences";
      linuxOnly = true;
      modules = [ ./fonts.nix ];
      settings = { pkgs, ... }: {
        home.packages = with pkgs; [
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-cjk-serif
        ];
      };
    })
    (feature {
      name = "desktop.fcitx";
      description = "Fcitx5 with Rime Ice";
      linuxOnly = true;
      modules = [ ../desktop/common/fcitx/home.nix ];
      settings = _: { i18n.inputMethod.enable = true; };
    })
    (feature {
      name = "desktop.theme";
      description = "the Colloid dark GTK theme and Papirus icons";
      linuxOnly = true;
      modules = [ ../themes/gtk/tokyo-night.nix ];
      settings = _: { gtk.enable = true; };
    })
    (feature {
      name = "desktop.cursor";
      description = "Nordzy cursors";
      linuxOnly = true;
      settings = { pkgs, lib, ... }: {
        home.pointerCursor = {
          enable = true;
          name = lib.mkDefault "Nordzy-cursors";
          package = lib.mkDefault pkgs.nordzy-cursor-theme;
          size = lib.mkDefault 24;
          gtk.enable = true;
          x11.enable = true;
        };
      };
    })
    (feature {
      name = "desktop.xfce";
      description = "personal XFCE settings (requires an existing XFCE session)";
      linuxOnly = true;
      modules = [ ../desktop/xfce/home.nix ];
    })
  ];
}

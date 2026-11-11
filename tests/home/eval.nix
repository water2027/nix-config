# nix eval --offline --impure --json --expr 'import ./tests/home/eval.nix { flake = builtins.getFlake ("path:" + toString ./.); }'
{ flake }:
let
  inherit (flake.inputs.nixpkgs) lib;
  pkgs = flake.homeConfigurations."generic-linux".pkgs;
  mkHome =
    extra:
    flake.inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs.inputs = flake.inputs;
      modules = [
        ../../modules/home
        {
          home.username = "home-test";
          home.homeDirectory = "/home/home-test";
          home.stateVersion = "25.11";
          targets.genericLinux.enable = true;
        }
        extra
      ];
    };
  disabled = (mkHome { }).config;
  enabled = mkHome {
    my = {
      editors.emacs.enable = true;
      editors.vscode.enable = true;
      shell = {
        zsh.enable = true;
        fzf.enable = true;
        starship.enable = true;
        zoxide.enable = true;
      };
      development = {
        node.enable = true;
        python.enable = true;
        nil.enable = true;
        direnv.enable = true;
      };
      home = {
        tools.enable = true;
        baseTools.enable = true;
        manager.enable = true;
        xdg.enable = true;
      };
      fonts.maple.enable = true;
      fonts.cjk.enable = true;
      desktop = {
        fcitx.enable = true;
        theme.enable = true;
        cursor.enable = true;
        xfce.enable = true;
        thunar.enable = true;
      };
      network.wireguardTools.enable = true;
      secrets.sshIdentity = {
        enable = true;
        source = "/run/user/1000/secrets/ssh_key";
        publicKey = "ssh-ed25519 test";
      };
    };
  };
  cfg = enabled.config;
  shellOnly = (mkHome { my.shell.zsh.enable = true; }).config;
  hasPackage = p: builtins.any (q: toString p == toString q) cfg.home.packages;
in
{
  disabledSettingsAreIsolated =
    assert !disabled.programs.emacs.enable;
    assert !disabled.programs.vscode.enable;
    assert !disabled.programs.zsh.enable;
    assert !disabled.i18n.inputMethod.enable;
    assert !disabled.gtk.enable;
    assert !(disabled.home.file ? ".emacs.d/init.el");
    assert !(disabled.home.sessionVariables ? FNM_DIR);
    assert !(disabled.home.activation ? deployRimeIce);
    assert !(disabled.home.shellAliases ? ls);
    assert !(disabled.xdg.configFile ? "xfce4/xfconf/xfce-perchannel-xml/xsettings.xml");
    assert disabled.my.desktopRuntime.sessions == { };
    assert !disabled.my.desktop.thunar.enable;
    assert !(disabled.home.file ? ".ssh/id_ed25519");
    true;

  standaloneSettings =
    assert cfg.programs.emacs.enable && cfg.programs.vscode.enable;
    assert cfg.home.file ? ".emacs.d/init.el";
    assert cfg.programs.vscode.profiles ? frontend;
    assert cfg.programs.zsh.enable && cfg.programs.fzf.enable;
    assert cfg.programs.zsh.package == null;
    assert !(hasPackage pkgs.zsh);
    assert cfg.programs.starship.enable && cfg.programs.zoxide.enable;
    assert cfg.programs.direnv.enable && cfg.programs.direnv.nix-direnv.enable;
    assert lib.hasInfix "fnm env" cfg.programs.zsh.initContent;
    assert cfg.programs.zsh.shellAliases ? e;
    assert !(cfg.home.shellAliases ? sops);
    assert cfg.home.shellAliases.ls == "eza";
    assert cfg.xdg.userDirs.enable;
    assert cfg.fonts.fontconfig.enable;
    assert hasPackage pkgs.maple-mono.NF-CN && hasPackage pkgs.noto-fonts-cjk-sans;
    assert
      hasPackage pkgs.fnm && hasPackage pkgs.pnpm && hasPackage pkgs.python3 && hasPackage pkgs.nil;
    assert cfg.i18n.inputMethod.enable && cfg.i18n.inputMethod.type == "fcitx5";
    assert cfg.home.activation ? deployRimeIce;
    assert cfg.gtk.enable && cfg.home.pointerCursor.enable;
    assert cfg.xdg.configFile ? "xfce4/xfconf/xfce-perchannel-xml/xsettings.xml";
    assert hasPackage cfg.my.desktop.thunar.package;
    assert hasPackage pkgs.wireguard-tools;
    assert hasPackage pkgs.sops && hasPackage pkgs.unzip;
    assert cfg.xdg.mimeApps.defaultApplications."inode/directory" == [ "thunar.desktop" ];
    assert cfg.home.file.".ssh/id_ed25519.pub".text == "ssh-ed25519 test";
    assert cfg.home.file ? ".ssh/id_ed25519";
    assert lib.all (a: a.assertion) cfg.assertions;
    true;

  independentShell =
    assert shellOnly.programs.zsh.enable;
    assert !(shellOnly.programs.zsh.shellAliases ? e);
    assert !(lib.hasInfix "fnm env" shellOnly.programs.zsh.initContent);
    true;

  invalidStandaloneSelectionsRejected =
    assert
      !(builtins.tryEval
        (mkHome {
          my.secrets.sshIdentity.enable = true;
        }).config.home.username
      ).success;
    assert
      !(builtins.tryEval
        (mkHome {
          my.secrets.sshIdentity = {
            enable = true;
            source = "relative/key";
          };
        }).config.home.username
      ).success;
    assert
      !(builtins.tryEval
        (mkHome {
          my.desktop.sessions.unknown = {
            enable = true;
            profile = "missing";
          };
        }).config.home.username
      ).success;
    true;

  systemShellStillWorks =
    let
      system = flake.nixosConfigurations.amd-laptop.config;
      systemHome = system.home-manager.users.water;
      darwin = flake.darwinConfigurations.macbook.config;
    in
    assert system.programs.zsh.enable;
    assert systemHome.programs.zsh.package != null;
    assert darwin.programs.zsh.enable;
    assert darwin.home-manager.users.water.programs.zsh.package != null;
    assert lib.hasInfix "fnm env" systemHome.programs.zsh.initContent;
    assert systemHome.programs.zsh.shellAliases ? e;
    true;

  activation = enabled.activationPackage.drvPath;
}

let
  feature = import ./feature.nix;
in
{
  imports = [
    (feature {
      name = "nix.settings";
      description = "personal Nix caches and garbage collection";
      shared = import ../nix/common.nix;
      nixos = _: { nix.settings.auto-optimise-store = true; };
    })
    (feature {
      name = "system.tools";
      description = "basic system command-line tools";
      shared = import ../system/packages.nix;
      nixos = { pkgs, ... }: {
        environment.enableAllTerminfo = false;
        environment.systemPackages = [ pkgs.unrar ];
        environment.sessionVariables.EDITOR = "vim";
      };
      darwin = _: { environment.variables.EDITOR = "vim"; };
    })
    (feature {
      name = "home.tools";
      description = "personal command-line tools and aliases";
      home = _: [ ../home/common.nix ];
    })
    (feature {
      name = "home.manager";
      description = "the Home Manager command-line program";
      home = _: [ { programs.home-manager.enable = true; } ];
    })
    (feature {
      name = "home.xdg";
      description = "explicit XDG user directories";
      platforms = [ "linux" ];
      home = _: [ ../home/xdg-user-dirs.nix ];
    })
    (feature {
      name = "system.locale";
      description = "US English locale and Shanghai timezone";
      platforms = [ "linux" ];
      nixos = { lib, ... }: {
        time.timeZone = lib.mkDefault "Asia/Shanghai";
        i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
      };
    })
    (feature {
      name = "security.pki";
      description = "blacklisted CA certificates";
      shared = _: {
        security.pki.caCertificateBlacklist = [
          "Comodo AAA Services root"
          # emSign ECC Root CA - G3 was removed from NSS >= 3.131.1; listing a
          # cert that no longer exists makes buildcatrust fail (exit 3).
        ];
      };
    })
    (feature {
      name = "development.nixLd";
      description = "running dynamically linked Linux binaries";
      platforms = [ "linux" ];
      nixos = _: { programs.nix-ld.enable = true; };
    })
    (feature {
      name = "development.nil";
      description = "the nil Nix language server";
      shared = { pkgs, ... }: { environment.systemPackages = [ pkgs.nil ]; };
    })
  ];
}

let
  feature = import ./feature.nix;
in
{
  imports = [
    (feature {
      name = "gaming.steam";
      description = "Steam with Proton GE";
      platforms = [ "linux" ];
      nixos = { pkgs, ... }: {
        programs.steam = {
          enable = true;
          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = true;
          extraCompatPackages = [
            pkgs.proton-ge-bin
            pkgs.dwproton-bin
          ];
        };
      };
    })
    (feature {
      name = "gaming.lutris";
      description = "lutris with proton-ge and dw-proton";
      platforms = [ "linux" ];
      home = { pkgs, ... }: [
        {
          programs.lutris = {
            enable = true;
            protonPackages = [
              pkgs.proton-ge-bin
              pkgs.dwproton-bin
            ];
            defaultWinePackage = pkgs.proton-ge-bin;
          };
        }
      ];
    })
    (feature {
      name = "gaming.prism-launcher";
      description = "Prism Launcher for Minecraft";
      platforms = [ "linux" ];
      home = _: [
        {
          programs.prismlauncher = {
            enable = true;
          };
        }
      ];
    })
  ];
}

let
  feature = import ./feature.nix;
in
{
  imports = [
    (feature {
      name = "storage.zram";
      description = "compressed RAM swap";
      platforms = [ "linux" ];
      nixos = { lib, ... }: {
        zramSwap = {
          enable = true;
          algorithm = lib.mkDefault "zstd";
          memoryPercent = lib.mkDefault 50;
        };
      };
    })
    (feature {
      name = "storage.swap";
      description = "a disk swap file";
      platforms = [ "linux" ];
      nixos = { lib, ... }: {
        swapDevices = lib.mkDefault [
          {
            device = "/var/lib/swapfile";
            size = 20480;
            priority = 0;
          }
        ];
      };
    })
    (feature {
      name = "storage.snapper";
      description = "scheduled Snapper snapshots (targets selected by the device)";
      platforms = [ "linux" ];
      nixos = { lib, ... }: {
        services.snapper = {
          snapshotInterval = lib.mkDefault "hourly";
          cleanupInterval = lib.mkDefault "1d";
        };
      };
    })
    (feature {
      name = "gaming.steam";
      description = "Steam with Proton GE";
      platforms = [ "linux" ];
      nixos = { pkgs, ... }: {
        programs.steam = {
          enable = true;
          remotePlay.openFirewall = true;
          dedicatedServer.openFirewall = true;
          extraCompatPackages = [ pkgs.proton-ge-bin ];
        };
      };
    })
  ];
}

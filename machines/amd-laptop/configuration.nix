{
  config,
  pkgs,
  username,
  lib,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../profiles/personal-linux.nix
  ];

  # This is the only feature-selection entry for this device.
  my = {
    desktop.sessions.niri = {
      enable = true;
      profile = "noctalia";
    };
    desktop.sessions.hyprland = {
      enable = true;
      profile = "noctalia";
    };
    desktop.defaultSession = "hyprland";
    desktop.silentSDDM.enable = true;
    gaming = {
      steam.enable = true;
      lutris.enable = true;
      prism-launcher.enable = true;
    };
    virtualisation.docker.enable = true;
    virtualisation.libvirt.enable = true;
    storage = {
      zram.enable = true;
      swap.enable = true;
      snapper.enable = true;
    };
    network.v2raya.enable = false;
    network.throne.enable = true;
    network.zerotier.enable = true;
    network.wireguardTools.enable = true;
    network.samba.enable = true;
    nix.proxy.enable = true;
    nix.proxy.url = "http://127.0.0.1:20172";
    secrets.sops.enable = true;
    secrets.sshIdentity.enable = true;
    apps = {
      zLibrary.enable = true;
      nomacs.enable = true;
      wine.enable = true;
      obs.enable = true;
      wechat.enable = true;
      feishu.enable = true;
      wemeet.enable = true;
      typst.enable = true;
      libreoffice.enable = true;
    };
  };

  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.kernelModules = [ "amdgpu" ];
    kernel.sysctl = {
      "net.ipv4.ip_forward" = 1;
      "net.ipv4.conf.all.forwarding" = 1;
    };
  };
  # linux-firmware 20260910 regresses DMCUB on Radeon 680M (Rembrandt).
  # Override only this blob, including in the initrd; remove after an upstream fix.
  hardware.firmware = lib.mkBefore [
    (pkgs.runCommand "rembrandt-dmcub-firmware-20260810"
      {
        src = pkgs.fetchFromGitLab {
          owner = "kernel-firmware";
          repo = "linux-firmware";
          tag = "20260810";
          hash = "sha256-P/fPpqaatp8Z2GV+I/OChiWGn6AhV+8w1RMFuX/LqHc=";
        };
        meta.priority = 0;
      }
      ''
        install -Dm644 "$src/amdgpu/yellow_carp_dmcub.bin" \
          "$out/lib/firmware/amdgpu/yellow_carp_dmcub.bin"
      ''
    )
  ];
  services.xserver.videoDrivers = [ "amdgpu" ];
  fileSystems."/".options = [ "compress=zstd" ];
  fileSystems."/home".options = [ "compress=zstd" ];

  networking.firewall = {
    enable = true;
    checkReversePath = false;
    allowedTCPPorts = [
      3000
    ];
    allowedUDPPorts = [

    ];
    interfaces.ap0 = {
      allowedUDPPorts = [
        53
        67
      ];
      allowedTCPPorts = [ 53 ];
    };
    # Throne redirects hotspot TCP traffic to a dynamically allocated local port.
    # Only accept redirected connections arriving from the hotspot interface.
    extraCommands = ''
      iptables -w -A nixos-fw -i ap0 -p tcp -m conntrack --ctstate DNAT -j nixos-fw-accept
    '';
  };
  services.zerotierone.joinNetworks = lib.mkIf config.my.network.zerotier.enable [
    "db64858fedb13696"
  ];
  users.users.${username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHWVsNhjx5eAEaXUXVAC5KGme6KNf6UJyv03khTHktVR water@w4ter.com"
  ];

  systemd.services.nix-daemon.environment = lib.mkIf config.my.nix.proxy.enable (
    let
      # ELPA archives are reachable directly; the proxy can fail during TLS negotiation.
      noProxy = "127.0.0.1,localhost,::1,.cn,mirrors.tuna.tsinghua.edu.cn,.tuna.tsinghua.edu.cn,mirrors.ustc.edu.cn,.ustc.edu.cn,elpa.gnu.org,elpa.nongnu.org";
    in
    {
      no_proxy = noProxy;
      NO_PROXY = noProxy;
    }
  );

  services.keyd.keyboards.default.settings.main = lib.mkIf config.my.hardware.keyd.enable {
    kpslash = "backslash";
  };
  programs.silentSDDM.settings = lib.mkIf config.my.desktop.silentSDDM.enable {
    General.scale = 1.6;
  };

  swapDevices = lib.mkIf config.my.storage.swap.enable [
    {
      device = "/var/lib/swapfile";
      size = 20480;
      priority = 0;
    }
  ];
  services.snapper.configs.home = lib.mkIf config.my.storage.snapper.enable {
    SUBVOLUME = "/home";
    ALLOW_USERS = [ username ];
    TIMELINE_CREATE = true;
    TIMELINE_CLEANUP = true;
    TIMELINE_LIMIT_HOURLY = "5";
    TIMELINE_LIMIT_DAILY = "7";
    TIMELINE_LIMIT_WEEKLY = "2";
    TIMELINE_LIMIT_MONTHLY = "0";
    TIMELINE_LIMIT_YEARLY = "0";
  };
  systemd.tmpfiles.rules = lib.mkIf config.my.gaming.steam.enable [
    "v /home/${username}/.local/share/Steam 0755 ${username} users -"
    "h /home/${username}/.local/share/Steam - - - - +C"
  ];

  home-manager.backupFileExtension = "hm-backup";
  home-manager.users.${username} = {
    imports = [ ./home.nix ];
    home.stateVersion = "25.11";
  };
  system.stateVersion = "25.11";
}

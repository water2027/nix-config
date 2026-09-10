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
    desktop.niri.enable = true;
    desktop.dms.enable = true;
    desktop.silentSDDM.enable = true;
    gaming.steam.enable = true;
    virtualisation.docker.enable = true;
    virtualisation.libvirt.enable = true;
    storage = {
      zram.enable = true;
      swap.enable = true;
      snapper.enable = true;
    };
    network.v2raya.enable = true;
    network.zerotier.enable = true;
    network.wireguardTools.enable = true;
    nix.proxy.enable = true;
    nix.proxy.url = "http://127.0.0.1:20172";
    secrets.sops.enable = true;
    secrets.sshIdentity.enable = true;
    apps = {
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
    kernelPackages = pkgs.linuxPackages;
    initrd.kernelModules = [ "amdgpu" ];
    kernel.sysctl = {
      "net.ipv4.ip_forward" = 1;
      "net.ipv4.conf.all.forwarding" = 1;
    };
  };
  services.xserver.videoDrivers = [ "amdgpu" ];
  services.displayManager.defaultSession = lib.mkIf config.my.desktop.hyprland.enable "hyprland";
  fileSystems."/".options = [ "compress=zstd" ];
  fileSystems."/home".options = [ "compress=zstd" ];

  networking.firewall.checkReversePath = false;
  networking.hosts."10.144.203.80" = [ "pi.local" ];
  services.zerotierone.joinNetworks = lib.mkIf config.my.network.zerotier.enable [
    "db64858fedb13696"
  ];
  users.users.${username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHWVsNhjx5eAEaXUXVAC5KGme6KNf6UJyv03khTHktVR water@w4ter.com"
  ];

  systemd.services.nix-daemon.environment = lib.mkIf config.my.nix.proxy.enable (
    let
      noProxy = "127.0.0.1,localhost,::1,.cn,mirrors.tuna.tsinghua.edu.cn,.tuna.tsinghua.edu.cn,mirrors.ustc.edu.cn,.ustc.edu.cn";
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

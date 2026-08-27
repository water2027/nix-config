{
  pkgs,
  inputs,
  username,
  hostname,
  lib,
  ...
}:

{
  imports = [
    ../../modules/nixos/common.nix
    ../../modules/nixos/secrets.nix
    ../../modules/nixos/zram.nix
    ../../modules/nixos/swap.nix
    ../../modules/nixos/user.nix
    ../../modules/nixos/virtualisation/libvirt.nix
    ../../modules/nixos/services/v2raya.nix
    ../../modules/nixos/programs/thunar.nix
    ../../modules/nixos/programs/steam.nix
    ../../modules/nixos/programs/bubblewrap.nix
    ../../modules/nixos/services/power-management.nix
    ../../modules/nixos/services/snapper.nix
    ../../modules/nixos/services/zerotier.nix
    ../../modules/desktop/hyprland/system.nix
    # ../../modules/desktop/xfce/system.nix
  ];

  zramSwap.enable = true;

  networking.firewall.checkReversePath = false;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = lib.mkDefault pkgs.stdenv.hostPlatform.isx86_64;
  };

  services.blueman.enable = true;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.displayManager.defaultSession = "hyprland";

  # dconf 服务：让非 GNOME 桌面上的应用（如 Chrome）能读取
  # org.gnome.desktop.interface.color-scheme 等系统颜色偏好。
  programs.dconf.enable = true;

  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        main = {
          capslock = "esc";
        };
      };
    };
  };

  home-manager = {
    backupFileExtension = "hm-backup";
    sharedModules = [
      inputs.nixvim.homeModules.nixvim
    ];
    extraSpecialArgs = { inherit inputs username; };
  };

  networking.networkmanager.enable = true;
  networking.hosts = {
    "10.144.203.80" = [ "pi.local" ];
  };

  services.avahi = {
    enable = true;
    # 只发现其他 mDNS 服务/解析 .local，不发布本机服务。
    nssmdns4 = true;
  };

  services.openssh.enable = true;

  services.v2raya.enable = true;
  services.zerotierone.enable = true;

  virtualisation.libvirtd.enable = true;
  programs.virt-manager.enable = true;

  virtualisation.docker = {
    enable = true;
    autoPrune = {
      enable = true;
      dates = "weekly";
    };
  };

  programs.steam.enable = true;

  programs.thunar.enable = true;
  services.gvfs.enable = true; # 提供回收站、挂载、网络共享等功能
  services.tumbler.enable = true; # 提供图片、视频等文件的缩略图支持

  services.xserver.enable = true;
  services.displayManager.sddm.enable = true;

  programs.hyprland.enable = true;
  programs.hyprlock.enable = true;
  services.dbus.enable = true;
  xdg.portal.enable = true;

  programs.zsh.enable = true;
  users.users.${username} = {
    shell = pkgs.zsh;
    extraGroups = [ "docker" ];
  };

  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    nil
    mpv
    ffmpeg
  ];

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];

  services.xserver.excludePackages = [ pkgs.xterm ];
}

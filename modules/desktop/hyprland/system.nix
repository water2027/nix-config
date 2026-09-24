{ pkgs, lib, ... }:

{
  programs.hyprland = {
    enable = true;
    # 是否开启 XWayland 以支持旧版应用
    xwayland.enable = true;
  };

  services.xserver.enable = true;
  services.dbus.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = lib.mkDefault pkgs.stdenv.hostPlatform.isx86_64;
  };
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
      # 提供 Wayland 下的屏幕捕获/录制（OBS 的 PipeWire 采集依赖它）
      pkgs.xdg-desktop-portal-hyprland
    ];
    config = {
      common.default = "*";
      hyprland.default = [ "hyprland" ];
    };
  };
}

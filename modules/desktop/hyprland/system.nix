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
      # 屏幕录制/截图用的 GTK 兜底 portal（OBS 的 PipeWire 采集也走它）
      pkgs.xdg-desktop-portal-gtk
      # 不要在这里手写 pkgs.xdg-desktop-portal-hyprland：programs.hyprland 已经
      # 把 cfg.portalPackage（= 给它 wrap 好的那份）塞进 extraPortals。手写的那份
      # 绑定的是未 wrap 的 pkgs.hyprland，是另一个 store path，两份都会被
      # systemd.packages 链进 user-units，同名 .service 第二次 ln -s 就会
      # "File exists" 而构建失败。
    ];
    config = {
      common.default = "*";
      hyprland.default = [ "hyprland" ];
    };
  };
}

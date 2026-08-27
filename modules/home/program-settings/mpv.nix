{ pkgs, ... }:

{
  programs.mpv = {
    enable = true;

    scripts = with pkgs.mpvScripts; [
      uosc
      thumbfast
      autoload
      mpris
    ];

    # uosc replaces mpv's built-in on-screen controller.
    config.osc = false;
  };
}

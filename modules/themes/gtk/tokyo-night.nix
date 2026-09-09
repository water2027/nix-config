{
  config,
  pkgs,
  lib,
  ...
}:
let
  myIconTheme = pkgs.papirus-icon-theme.override { color = "black"; };
  useColloid =
    config.gtk.theme != null
    && config.gtk.theme.name == "Colloid-Dark"
    && config.gtk.theme.package == pkgs.colloid-gtk-theme;
in
{
  home.packages = lib.optionals useColloid [ pkgs.colloid-gtk-theme ];

  dconf = {
    enable = true;
    settings."org/gnome/desktop/interface".color-scheme = lib.mkDefault "prefer-dark";
  };
  gtk = {
    gtk4.theme = lib.mkDefault null;
    theme = {
      name = lib.mkDefault "Colloid-Dark";
      package = lib.mkDefault pkgs.colloid-gtk-theme;
    };
    iconTheme = {
      name = lib.mkDefault "Papirus-Dark";
      package = lib.mkDefault myIconTheme;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = lib.mkDefault 1;
    gtk2.extraConfig = lib.mkDefault ''
      gtk-application-prefer-dark-theme = 1
    '';
  };

  # These assets belong to Colloid; do not leave them behind after a theme override.
  xdg.configFile = lib.mkIf useColloid {
    "gtk-4.0/assets".source = "${pkgs.colloid-gtk-theme}/share/themes/Colloid-Dark/gtk-4.0/assets";
    "gtk-4.0/gtk.css".source = "${pkgs.colloid-gtk-theme}/share/themes/Colloid-Dark/gtk-4.0/gtk.css";
    "gtk-4.0/gtk-dark.css".source =
      "${pkgs.colloid-gtk-theme}/share/themes/Colloid-Dark/gtk-4.0/gtk-dark.css";
  };
}

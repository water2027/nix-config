{ ... }:
{
  programs.niri = {
    enable = true;
    useNautilus = false;
  };
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}

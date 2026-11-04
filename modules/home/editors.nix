{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.nixvim.homeModules.nixvim
    ./program-settings/nixvim.nix
  ];

  options.my.editors.nixvim.enable = lib.mkEnableOption "Neovim configured through Nixvim";

  config = lib.mkIf config.my.editors.nixvim.enable {
    programs.nixvim.enable = true;
  };
}

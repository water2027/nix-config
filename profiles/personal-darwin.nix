{ lib, ... }:
{
  imports = [ ./development.nix ];
  my = {
    darwin.preferences.enable = lib.mkDefault true;
    darwin.homebrew.enable = lib.mkDefault true;
    darwin.utilities.enable = lib.mkDefault true;
    editors.vscode.enable = lib.mkDefault true;
    apps.googleChrome.enable = lib.mkDefault true;
    apps.codex.enable = lib.mkDefault true;
    apps.proxychains.enable = lib.mkDefault true;
  };
}

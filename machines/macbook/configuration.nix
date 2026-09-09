{ username, ... }:
{
  imports = [ ../../profiles/personal-darwin.nix ];

  # Override profile selections here, e.g. my.editors.vscode.enable = false;
  home-manager.users.${username}.home.stateVersion = "25.11";
  system.stateVersion = 4;
}

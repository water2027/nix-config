{ pkgs, ... }:
let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  pnpmHome = if isDarwin then "$HOME/Library/pnpm" else "$HOME/.local/share/pnpm";
  fnmHome = if isDarwin then "$HOME/Library/Application Support/fnm" else "$HOME/.local/share/fnm";
in
{
  home.packages = [
    pkgs.fnm
    pkgs.pnpm
  ];
  home.sessionVariables = {
    PNPM_HOME = pnpmHome;
    FNM_DIR = fnmHome;
  };
  home.sessionPath = [
    "${pnpmHome}/bin"
    pnpmHome
    "${fnmHome}/aliases/default/bin"
  ];
}

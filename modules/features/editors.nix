let
  feature = import ./feature.nix;
in
{
  imports = [
    (feature {
      name = "editors.emacs";
      description = "Emacs and its personal configuration";
      home = { pkgs, lib, ... }: [
        ../home/program-settings/emacs.nix
        {
          programs.emacs = {
            enable = true;
            package = lib.mkDefault (if pkgs.stdenv.hostPlatform.isLinux then pkgs.emacs-pgtk else pkgs.emacs);
          };
        }
      ];
    })
    (feature {
      name = "editors.nixvim";
      description = "Neovim configured through Nixvim";
      home = _: [
        ../home/program-settings/nixvim.nix
        { programs.nixvim.enable = true; }
      ];
    })
    (feature {
      name = "editors.vscode";
      description = "VS Code and its extension profiles";
      darwin = { lib, ... }: {
        my.darwin.homebrew.enable = lib.mkDefault true;
        homebrew.casks = [ "visual-studio-code" ];
      };
      home = { pkgs, lib, ... }: [
        ../home/program-settings/vscode.nix
        {
          programs.vscode = {
            enable = true;
            package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (lib.mkDefault null);
          };
        }
      ];
    })
  ];
}

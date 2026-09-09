let
  feature = import ./feature.nix;
in
{
  imports = [
    (feature {
      name = "shell.zsh";
      description = "Zsh with personal configuration";
      shared = _: { programs.zsh.enable = true; };
      nixos = { pkgs, username, ... }: { users.users.${username}.shell = pkgs.zsh; };
      home = _: [
        ../shell/zsh.nix
        { programs.zsh.enable = true; }
      ];
    })
    (feature {
      name = "shell.fzf";
      description = "fzf shell integration";
      home = _: [ { programs.fzf.enable = true; } ];
    })
    (feature {
      name = "shell.starship";
      description = "the Starship prompt";
      home = _: [ { programs.starship.enable = true; } ];
    })
    (feature {
      name = "shell.zoxide";
      description = "zoxide directory navigation";
      home = _: [ { programs.zoxide.enable = true; } ];
    })
    (feature {
      name = "development.node";
      description = "fnm and pnpm for Node development";
      darwin = { lib, ... }: {
        my.darwin.homebrew.enable = lib.mkDefault true;
        homebrew.brews = [ "fnm" ];
      };
      home = _: [ ../home/node.nix ];
    })
    (feature {
      name = "development.python";
      description = "Python 3";
      home = { pkgs, ... }: [ { home.packages = [ pkgs.python3 ]; } ];
    })
    (feature {
      name = "development.direnv";
      description = "direnv with nix-direnv";
      home = _: [
        ../home/program-settings/direnv.nix
        { programs.direnv.enable = true; }
      ];
    })
  ];
}

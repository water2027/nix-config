{
  description = "water's nixos config";

  inputs = {
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixos-unstable";
    };

    darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
    };

    # Packages every coding agent from one place, built daily and served from
    # cache.numtide.com. Deliberately does not follow our nixpkgs: this flake is
    # only tested against its own pin, and our pin is older than that one.
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
    };

    silentSDDM = {
      url = "github:uiriansan/SilentSDDM";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    rime-ice = {
      url = "github:iDvel/rime-ice";
      flake = false;
    };

    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      darwin,
      ...
    }@inputs:
    let
      mkPkgs =
        system:
        import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
            # Home Manager still generates a GTK2 input-method cache.
            # Remove this exception once its input-method module drops GTK2.
            problems.handlers."gtk+".broken = "warn";
            permittedInsecurePackages = [
              # Required by vue-language-server's build-time pnpm pin.
              "pnpm-10.34.0"
              # Koodo Reader
              "electron-41.10.6"
              "electron-41.10.7"
            ];
          };
          overlays = [
            inputs.nix-vscode-extensions.overlays.default
          ];
        };
      mkHost =
        {
          system,
          username,
          hostname,
        }:
        nixpkgs.lib.nixosSystem {
          system = system;
          pkgs = mkPkgs system;
          specialArgs = {
            inherit inputs system;
            username = username;
            hostname = hostname;
          };
          modules = [
            ./modules/platforms/nixos.nix
            ./machines/${hostname}/configuration.nix
          ];
        };
      mkDarwinHost =
        {
          system,
          username,
          hostname,
        }:
        darwin.lib.darwinSystem {
          system = system;
          pkgs = mkPkgs system;
          specialArgs = {
            inherit inputs system;
            username = username;
            hostname = hostname;
          };
          modules = [
            ./modules/platforms/darwin.nix
            ./machines/${hostname}/configuration.nix
          ];
        };
    in
    {
      homeConfigurations."water@generic-linux" = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = mkPkgs "x86_64-linux";
        extraSpecialArgs = {
          inherit inputs;
          username = "water";
        };
        modules = [ ./machines/generic-linux/home.nix ];
      };

      nixosConfigurations = {
        "amd-laptop" = mkHost {
          hostname = "amd-laptop";
          system = "x86_64-linux";
          username = "water";
        };
      };
      darwinConfigurations = {
        "macbook" = mkDarwinHost {
          hostname = "macbook";
          system = "aarch64-darwin";
          username = "water";
        };
      };
    };
}

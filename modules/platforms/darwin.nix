{
  config,
  inputs,
  username,
  hostname,
  lib,
  ...
}:
{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    ../features
  ];
  networking.hostName = hostname;
  system.primaryUser = username;
  assertions = [
    {
      assertion =
        config.homebrew.enable || (config.homebrew.casks == [ ] && config.homebrew.brews == [ ]);
      message = "Selected Homebrew applications require my.darwin.homebrew.enable.";
    }
  ];
  users.users.${username}.home = lib.mkDefault "/Users/${username}";
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs username; };
    sharedModules = [ inputs.nixvim.homeModules.nixvim ];
    users.${username} = {
      home.username = username;
      home.homeDirectory = lib.mkDefault "/Users/${username}";
    };
  };
}

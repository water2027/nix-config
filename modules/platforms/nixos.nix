{
  inputs,
  username,
  hostname,
  lib,
  ...
}:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    inputs.sops-nix.nixosModules.sops
    inputs.silentSDDM.nixosModules.default
    ../features
  ];
  networking.hostName = hostname;
  networking.enableIPv6 = false;
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    extraGroups = [ "wheel" ];
  };
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs username; };
    sharedModules = [ inputs.nixvim.homeModules.nixvim ];
    users.${username} = {
      home.username = username;
      home.homeDirectory = lib.mkDefault "/home/${username}";
    };
  };
}

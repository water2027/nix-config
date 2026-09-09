{
  config,
  osConfig,
  lib,
  ...
}:
{
  home.file = lib.mkIf osConfig.my.secrets.sops.enable {
    ".ssh/id_ed25519".source = config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets.ssh_key.path;
    ".ssh/id_ed25519.pub".text =
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHWVsNhjx5eAEaXUXVAC5KGme6KNf6UJyv03khTHktVR water@w4ter.com";
  };
}

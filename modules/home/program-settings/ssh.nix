{
  config,
  lib,
  ...
}:

{
  config = lib.mkIf config.my.apps.ssh.enable {
    programs.ssh = {
      settings = {
        "github.com" = {
          HostName = "ssh.github.com";
          User = "git";
          Port = 443;
        };
      };
      extraConfig = ''
        Include ~/.ssh/config.local
      '';
    };

    home.activation.createSshDir = lib.hm.dag.entryBefore [ "checkLinkTargets" ] ''
      mkdir -p ${config.home.homeDirectory}/.ssh
      chmod 700 ${config.home.homeDirectory}/.ssh
    '';
  };
}

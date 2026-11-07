{
  pkgs,
  lib,
  osConfig ? { },
  ...
}:

{
  home.packages = with pkgs; [
    fastfetch
    btop
    ripgrep
    fd
    bat
    eza
    tealdeer
    lazygit
  ];

  home.shellAliases = {
    ls = "eza";
    ll = "ls -lh";
    l = "ll -A";

    find = "fd";
    cat = "bat";

    cls = "clear";
  }
  //
    lib.optionalAttrs (pkgs.stdenv.hostPlatform.isLinux && (osConfig.my.secrets.sops.enable or false))
      {
        sops = "SOPS_AGE_KEY=$(sudo ssh-to-age -private-key -i /etc/ssh/ssh_host_ed25519_key) sops";
      };

}

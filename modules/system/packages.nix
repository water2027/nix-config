{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    sops
    ssh-to-age

    zip
    unzip
    p7zip
    gnutar
    lz4
    zstd
  ];
}

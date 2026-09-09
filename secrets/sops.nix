{
  username,
  ...
}:

{
  sops = {
    # 默认加密文件路径
    defaultSopsFile = ./keys.yaml;
    # 默认导入格式
    defaultSopsFormat = "yaml";

    # Use sops-nix's SSH-host-key defaults only when OpenSSH is enabled.
    # Other devices must provision sops.age.keyFile or sops.age.sshKeyPaths.

    secrets = {
      github_token_nix = {
        owner = username;
      };
      ssh_key = {
        owner = username;
        group = "users";

        mode = "0400";
      };
      dsapi_key = {
        owner = username;
        group = "users";

        mode = "0400";
      };
    };
  };
}

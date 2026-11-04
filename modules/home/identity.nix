{ config, lib, ... }:
let
  cfg = config.my.secrets.sshIdentity;
in
{
  options.my.secrets.sshIdentity = {
    enable = lib.mkEnableOption "linking an existing SSH identity into ~/.ssh";
    source = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/run/user/1000/secrets/ssh_key";
      description = "Absolute path to an existing private key; its contents are never copied into the Nix store.";
    };
    publicKey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional public key text for ~/.ssh/id_ed25519.pub.";
    };
  };
  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = cfg.source != null && lib.hasPrefix "/" cfg.source;
        message = "my.secrets.sshIdentity.source must be an absolute path to an existing key.";
      }
    ];
    home.file = lib.mkIf (cfg.source != null) {
      ".ssh/id_ed25519".source = config.lib.file.mkOutOfStoreSymlink cfg.source;
      ".ssh/id_ed25519.pub" = lib.mkIf (cfg.publicKey != null) { text = cfg.publicKey; };
    };
  };
}

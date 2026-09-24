{ lib, ... }:
let
  inherit (lib) mkOption types;
  binding = types.submodule {
    options = {
      modifiers = mkOption {
        type = types.listOf (
          types.enum [
            "Mod"
            "Shift"
            "Ctrl"
            "Alt"
            "Super"
          ]
        );
        default = [ ];
      };
      key = mkOption { type = types.str; };
      action = mkOption { type = types.str; };
      repeat = mkOption {
        type = types.bool;
        default = false;
      };
      allowWhenLocked = mkOption {
        type = types.bool;
        default = false;
      };
      trigger = mkOption {
        type = types.enum [
          "press"
          "release"
        ];
        default = "press";
      };
      mouse = mkOption {
        type = types.bool;
        default = false;
      };
      allowInhibiting = mkOption {
        type = types.bool;
        default = true;
      };
    };
  };
  bindings = types.attrsOf (types.nullOr binding);
in
{
  options.my.desktop = {
    profiles = mkOption {
      default = { };
      type = types.attrsOf (
        types.submodule {
          options = {
            preset = mkOption {
              type = types.nullOr types.str;
              default = null;
            };
            providers = mkOption {
              type = types.attrsOf (types.nullOr types.str);
              default = { };
            };
            panels = mkOption {
              type = types.nullOr (types.listOf types.str);
              default = null;
            };
            componentSettings = mkOption {
              type = types.attrsOf types.attrs;
              default = { };
            };
          };
        }
      );
    };
    sessions = mkOption {
      default = { };
      type = types.attrsOf (
        types.submodule {
          options = {
            enable = lib.mkEnableOption "this compositor session";
            profile = mkOption {
              type = types.str;
              default = "classic";
            };
            bindings = mkOption {
              type = bindings;
              default = { };
            };
          };
        }
      );
    };
    bindings = mkOption {
      type = bindings;
      default = { };
    };
    defaultSession = mkOption {
      type = types.nullOr types.str;
      default = null;
    };
  };
}

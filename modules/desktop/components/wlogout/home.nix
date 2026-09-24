{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./style.nix ];
  config = lib.mkIf (builtins.elem "wlogout" config.my.desktopRuntime.usedComponents) {
    programs.wlogout.enable = true;
    my.desktopRuntime.components.wlogout =
      {
        actions,
        sessionActions,
        session,
        ...
      }:
      let
        command = lib.escapeShellArgs;
        power = pkgs.writeShellApplication {
          name = "desktop-power-${session}";
          text = ''
            ${pkgs.procps}/bin/pkill -x wlogout >/dev/null 2>&1 || true
            case "''${1:-}" in
              ${lib.optionalString (actions ? lock) "lock) exec ${command actions.lock} ;;"}
              logout) exec ${command sessionActions."session.logout"} ;;
              shutdown) exec ${pkgs.systemd}/bin/systemctl poweroff ;;
              reboot|suspend|hibernate) exec ${pkgs.systemd}/bin/systemctl "$1" ;;
              *) exit 64 ;;
            esac
          '';
        };
        entry = label: text: keybind: {
          inherit label text keybind;
          action = "${lib.getExe power} ${label}";
        };
        layout = pkgs.writeText "wlogout-${session}.json" (
          lib.concatMapStringsSep "\n" builtins.toJSON (
            lib.optional (actions ? lock) (entry "lock" "锁定 (l)" "l")
            ++ [
              (entry "hibernate" "休眠 (h)" "h")
              (entry "logout" "登出 (e)" "e")
              (entry "shutdown" "关机 (s)" "s")
              (entry "suspend" "睡眠 (u)" "u")
              (entry "reboot" "重启 (r)" "r")
            ]
          )
        );
        toggle = pkgs.writeShellApplication {
          name = "desktop-power-menu-${session}";
          text = ''
            if ${pkgs.procps}/bin/pgrep -x wlogout >/dev/null; then
              ${pkgs.procps}/bin/pkill -x wlogout
              exit 0
            fi
            exec ${lib.getExe pkgs.wlogout} --layout ${layout}
          '';
        };
      in
      {
        actions."powerMenu.toggle" = [ (lib.getExe toggle) ];
      };
  };
}

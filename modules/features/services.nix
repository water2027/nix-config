{ lib, ... }:
let
  feature = import ./feature.nix;
in
{
  options.my.nix.proxy.url = lib.mkOption {
    type = lib.types.str;
    default = "http://127.0.0.1:20172";
    description = "HTTP proxy URL used by the Nix daemon when my.nix.proxy.enable is set.";
  };
  imports = [
    (feature {
      name = "network.networkmanager";
      description = "NetworkManager";
      platforms = [ "linux" ];
      nixos = { username, ... }: {
        networking.networkmanager.enable = true;
        users.users.${username}.extraGroups = [ "networkmanager" ];
      };
    })
    (feature {
      name = "network.avahi";
      description = "mDNS discovery";
      platforms = [ "linux" ];
      nixos = _: {
        services.avahi = {
          enable = true;
          nssmdns4 = true;
        };
      };
    })
    (feature {
      name = "network.samba";
      description = "Samba with user-managed shares and network discovery";
      platforms = [ "linux" ];
      nixos =
        {
          config,
          lib,
          pkgs,
          username,
          ...
        }:
        {
          services.samba = {
            enable = true;
            openFirewall = true;
            winbindd.enable = false;
            usershares = {
              enable = true;
              group = "sambashare";
            };
            settings.global = {
              "workgroup" = "WORKGROUP";
              "server role" = "standalone server";
              "map to guest" = "Never";
              "usershare allow guests" = false;
              "usershare owner only" = true;
            };
          };
          services.samba-wsdd = {
            enable = true;
            openFirewall = true;
          };
          users.users.${username}.extraGroups = [ config.services.samba.usershares.group ];
          programs.thunar.plugins = lib.mkIf config.my.desktop.thunar.enable [
            pkgs.thunar-shares-plugin
          ];
        };
    })
    (feature {
      name = "network.openssh";
      description = "the OpenSSH server";
      platforms = [ "linux" ];
      nixos = _: { services.openssh.enable = true; };
    })
    (feature {
      name = "network.v2raya";
      description = "v2rayA using Xray";
      platforms = [ "linux" ];
      nixos = { pkgs, ... }: {
        services.v2raya = {
          enable = true;
          cliPackage = pkgs.xray;
        };
        systemd.services.v2raya.environment = {
          V2RAYA_IPV6_SUPPORT = "off";
          V2RAYA_ADDRESS = "127.0.0.1:2017";
        };
      };
    })
    (feature {
      name = "network.throne";
      description = "Throne with TUN support";
      platforms = [ "linux" ];
      nixos = _: {
        programs.throne = {
          enable = true;
          tunMode.enable = true;
        };
      };
    })
    (feature {
      name = "network.zerotier";
      description = "ZeroTier (networks are selected by the device)";
      platforms = [ "linux" ];
      nixos = _: { services.zerotierone.enable = true; };
    })
    (feature {
      name = "network.wireguardTools";
      description = "WireGuard tools";
      platforms = [ "linux" ];
      home = { pkgs, ... }: [ { home.packages = [ pkgs.wireguard-tools ]; } ];
    })
    (feature {
      name = "nix.proxy";
      description = "a proxy for the Nix daemon";
      platforms = [ "linux" ];
      nixos =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          # Mutable overrides take precedence over the declarative defaults below.
          # Editing this file only requires a daemon restart, not a system rebuild.
          systemd.services.nix-daemon.serviceConfig.EnvironmentFile = [
            "-/var/lib/nix-daemon-proxy.env"
          ];
          systemd.services.nix-daemon.environment = {
            http_proxy = lib.mkDefault config.my.nix.proxy.url;
            https_proxy = lib.mkDefault config.my.nix.proxy.url;
            HTTP_PROXY = lib.mkDefault config.my.nix.proxy.url;
            HTTPS_PROXY = lib.mkDefault config.my.nix.proxy.url;
          };
          environment.systemPackages = [
            (pkgs.writeShellApplication {
              name = "nix-proxy";
              runtimeInputs = [
                pkgs.coreutils
                pkgs.systemd
              ];
              text = ''
                proxy_file=/var/lib/nix-daemon-proxy.env
                usage() {
                  echo "Usage: sudo nix-proxy {set URL|off|reset|status}"
                }
                action="''${1:-}"
                case "$action" in
                  set) [[ $# == 2 ]] || { usage >&2; exit 1; } ;;
                  off|reset|status) [[ $# == 1 ]] || { usage >&2; exit 1; } ;;
                  -h|--help) usage; exit 0 ;;
                  *) usage >&2; exit 1 ;;
                esac
                if [[ $EUID != 0 ]]; then
                  echo "Run this command with sudo." >&2
                  exit 1
                fi
                case "$action" in
                  set|off)
                    url="''${2:-}"
                    if [[ "$action" == set ]]; then
                      case "$url" in
                        http://?*|https://?*|socks5://?*|socks5h://?*) ;;
                        *) echo "Expected an HTTP, HTTPS, SOCKS5 or SOCKS5H proxy URL." >&2; exit 1 ;;
                      esac
                      case "$url" in
                        *[[:space:]]*|*\"*|*\'*|*\\*)
                          echo "URL must not contain whitespace, quotes or backslashes; percent-encode them." >&2
                          exit 1
                          ;;
                      esac
                    fi
                    umask 077
                    temporary=$(mktemp /var/lib/.nix-daemon-proxy.XXXXXX)
                    trap 'rm -f "$temporary"' EXIT
                    for variable in http_proxy https_proxy HTTP_PROXY HTTPS_PROXY; do
                      printf '%s=%s\n' "$variable" "$url"
                    done > "$temporary"
                    printf 'all_proxy=\nALL_PROXY=\n' >> "$temporary"
                    mv -f "$temporary" "$proxy_file"
                    ;;
                  reset) rm -f "$proxy_file" ;;
                  status)
                    if [[ -f "$proxy_file" ]]; then
                      echo "Override file: $proxy_file (takes effect on daemon restart)."
                    else
                      echo "Using the proxy defaults from the NixOS configuration."
                    fi
                    systemctl is-active nix-daemon.service
                    exit 0
                    ;;
                esac
                systemctl restart nix-daemon.service
                echo "Nix daemon proxy updated ($action)."
              '';
            })
          ];
        };
    })
    (feature {
      name = "hardware.bluetooth";
      description = "Bluetooth and Blueman";
      platforms = [ "linux" ];
      nixos = _: {
        hardware.bluetooth = {
          enable = true;
          powerOnBoot = true;
        };
        services.blueman.enable = true;
      };
    })
    (feature {
      name = "hardware.audio";
      description = "PipeWire audio";
      platforms = [ "linux" ];
      nixos = { pkgs, lib, ... }: {
        security.rtkit.enable = true;
        services.pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = lib.mkDefault pkgs.stdenv.hostPlatform.isx86_64;
          pulse.enable = true;
        };
      };
    })
    (feature {
      name = "hardware.powerManagement";
      description = "UPower and power-profiles-daemon";
      platforms = [ "linux" ];
      nixos = import ../nixos/services/power-management.nix;
    })
    (feature {
      name = "hardware.keyd";
      description = "Caps Lock to Escape using keyd";
      platforms = [ "linux" ];
      nixos = { lib, ... }: {
        services.keyd = {
          enable = true;
          keyboards.default = {
            ids = [ "*" ];
            settings.main.capslock = lib.mkDefault "esc";
          };
        };
      };
    })
    (feature {
      name = "virtualisation.docker";
      description = "Docker with weekly image pruning";
      platforms = [ "linux" ];
      nixos = { username, ... }: {
        virtualisation.docker = {
          enable = true;
          autoPrune = {
            enable = true;
            dates = "weekly";
          };
        };
        users.users.${username}.extraGroups = [ "docker" ];
      };
    })
    (feature {
      name = "virtualisation.libvirt";
      description = "libvirt and virt-manager";
      platforms = [ "linux" ];
      nixos = { username, ... }: {
        virtualisation.libvirtd.enable = true;
        programs.virt-manager.enable = true;
        users.users.${username}.extraGroups = [ "libvirtd" ];
      };
    })
    (feature {
      name = "virtualisation.waydroid";
      description = "Waydroid";
      platforms = [ "linux" ];
      nixos = _: {
        virtualisation.waydroid.enable = true;
        networking.firewall.trustedInterfaces = [ "waydroid0" ];
      };
    })
    (feature {
      name = "system.bubblewrap";
      description = "Bubblewrap";
      platforms = [ "linux" ];
      nixos = import ../nixos/programs/bubblewrap.nix;
    })
    (feature {
      name = "secrets.sops";
      description = "personal SOPS secrets and the Nix GitHub token";
      platforms = [ "linux" ];
      nixos =
        {
          config,
          username,
          lib,
          ...
        }@args:
        lib.mkMerge [
          (import ../../secrets/sops.nix args)
          {
            nix.extraOptions = ''
              !include ${config.sops.secrets.github_token_nix.path}
            '';
          }
        ];
    })
    (feature {
      name = "secrets.sshIdentity";
      description = "the SOPS-managed personal SSH identity";
      platforms = [ "linux" ];
      nixos =
        {
          config,
          lib,
          username,
          ...
        }:
        {
          my.secrets.sops.enable = lib.mkDefault true;
          assertions = [
            {
              assertion = config.my.secrets.sops.enable;
              message = "my.secrets.sshIdentity requires my.secrets.sops.enable.";
            }
          ];
          systemd.tmpfiles.rules = [ "d /home/${username}/.ssh 0700 ${username} users - -" ];
        };
      home = _: [ ../home/ssh-identity.nix ];
    })
  ];
}

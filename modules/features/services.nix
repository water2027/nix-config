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
      nixos = { config, lib, ... }: {
        systemd.services.nix-daemon.environment = {
          http_proxy = lib.mkDefault config.my.nix.proxy.url;
          https_proxy = lib.mkDefault config.my.nix.proxy.url;
          HTTP_PROXY = lib.mkDefault config.my.nix.proxy.url;
          HTTPS_PROXY = lib.mkDefault config.my.nix.proxy.url;
        };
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

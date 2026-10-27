let
  feature = import ./feature.nix;

  # Coding agents, all packaged by the llm-agents flake input. Adding one is a
  # single entry here; platforms default to every platform the flake supports.
  agents = [
    {
      name = "claudeCode";
      description = "Claude Code";
      package = "claude-code";
    }
    {
      name = "codex";
      description = "Codex";
      package = "codex";
    }
    {
      name = "dsh";
      description = "DeepSeek Harness";
      package = "dsh";
    }
    {
      name = "pi";
      description = "Pi coding agent";
      package = "pi";
    }
  ];
in
{
  imports = [
    (feature {
      name = "apps.git";
      description = "Git with personal settings";
      shared = { pkgs, ... }: { environment.systemPackages = [ pkgs.git ]; };
      home = _: [
        ../home/program-settings/git.nix
        { programs.git.enable = true; }
      ];
    })
    (feature {
      name = "apps.kitty";
      description = "the Kitty terminal";
      darwin = { lib, ... }: {
        my.darwin.homebrew.enable = lib.mkDefault true;
        homebrew.casks = [ "kitty" ];
      };
      home = _: [
        ../home/program-settings/kitty.nix
        { programs.kitty.enable = true; }
      ];
    })
    (feature {
      name = "apps.ssh";
      description = "SSH client settings";
      home = _: [
        ../home/program-settings/ssh.nix
        { programs.ssh.enable = true; }
      ];
    })
    (feature {
      name = "apps.proxychains";
      description = "proxychains with a personal proxy configuration";
      shared = { pkgs, ... }: { environment.systemPackages = [ pkgs.proxychains-ng ]; };
      home =
        { pkgs, lib, ... }:
        lib.optionals pkgs.stdenv.hostPlatform.isLinux [ ../home/program-settings/proxychains.nix ];
    })
    (feature {
      name = "apps.obs";
      description = "OBS with Vulkan capture";
      platforms = [ "linux" ];
      home = _: [ ../home/program-settings/obs.nix ];
    })
    (feature {
      name = "apps.googleChrome";
      description = "Google Chrome";
      nixos = { pkgs, username, ... }: {
        home-manager.users.${username}.home.packages = [ pkgs.google-chrome ];
      };
      darwin = { lib, ... }: {
        my.darwin.homebrew.enable = lib.mkDefault true;
        homebrew.casks = [ "google-chrome" ];
      };
    })
    (feature {
      name = "apps.firefox";
      description = "Firefox as the default web browser";
      platforms = [ "linux" ];
      home = { pkgs, lib, ... }: [
        {
          home.packages = [ pkgs.firefox ];
          xdg.mimeApps = {
            enable = true;
            defaultApplications = lib.genAttrs [
              "text/html"
              "x-scheme-handler/http"
              "x-scheme-handler/https"
              "x-scheme-handler/about"
              "x-scheme-handler/unknown"
            ] (_: lib.mkDefault "firefox.desktop");
          };
        }
      ];
    })
    (feature {
      name = "apps.tomat";
      description = "the Tomat timer";
      platforms = [ "linux" ];
      home = _: [
        {
          services.tomat = {
            enable = true;
            settings.display.icons = {
              play = "▶";
              pause = "Ⅱ";
              stop = "■";
            };
          };
        }
      ];
    })
    (feature {
      name = "apps.yazi";
      description = "the Yazi terminal file manager";
      home = _: [
        {
          programs.yazi = {
            enable = true;
            shellWrapperName = "y";
          };
        }
      ];
    })
  ]
  ++
    map
      (
        app:
        feature {
          name = "apps.${app.name}";
          description = app.description;
          platforms =
            app.platforms or [
              "linux"
              "darwin"
            ];
          home = { pkgs, ... }: [ { home.packages = app.packages pkgs; } ];
        }
      )
      [
        {
          name = "gh";
          description = "GitHub CLI";
          packages = p: [ p.gh ];
        }
        {
          name = "koodoReader";
          description = "Koodo Reader";
          platforms = [ "linux" ];
          packages = p: [ p.koodo-reader ];
        }
        {
          name = "obsidian";
          description = "note software";
          packages = p: [ p.obsidian ];
        }
        {
          name = "translateShell";
          description = "translate-shell";
          packages = p: [ p.translate-shell ];
        }
        {
          name = "wechat";
          description = "WeChat";
          platforms = [ "linux" ];
          packages = p: [ p.wechat ];
        }
        {
          name = "feishu";
          description = "Feishu";
          platforms = [ "linux" ];
          packages = p: [ p.feishu ];
        }
        {
          name = "wemeet";
          description = "Tencent Meeting";
          platforms = [ "linux" ];
          packages = p: [ p.wemeet ];
        }
        {
          name = "typst";
          description = "Typst and Tinymist";
          packages = p: [
            p.typst
            p.tinymist
          ];
        }
        {
          name = "libreoffice";
          description = "LibreOffice";
          platforms = [ "linux" ];
          packages = p: [ p.libreoffice-qt ];
        }
        {
          name = "chatgpt";
          description = "ChatGPT desktop app";
          platforms = [ "linux" ];
          packages = p: [ p.chatgpt ];
        }
      ]
  ++ map (
    agent:
    feature {
      name = "apps.${agent.name}";
      description = agent.description;
      platforms =
        agent.platforms or [
          "linux"
          "darwin"
        ];
      home = { inputs, pkgs, ... }: [
        {
          home.packages = [
            inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.${agent.package}
          ];
        }
      ];
    }
  ) agents;
}

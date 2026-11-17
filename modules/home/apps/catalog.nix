let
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
[
  {
    name = "git";
    description = "Git with personal settings";
    shared = { pkgs, ... }: { environment.systemPackages = [ pkgs.git ]; };
    home = _: [
      { programs.git.enable = true; }
    ];
  }
  {
    name = "kitty";
    description = "the Kitty terminal";
    darwin = { lib, ... }: {
      my.darwin.homebrew.enable = lib.mkDefault true;
      homebrew.casks = [ "kitty" ];
    };
    home = _: [
      { programs.kitty.enable = true; }
    ];
  }
  {
    name = "ssh";
    description = "SSH client settings";
    home = _: [
      { programs.ssh.enable = true; }
    ];
  }
  {
    name = "proxychains";
    description = "proxychains with a personal proxy configuration";
    shared = { pkgs, ... }: { environment.systemPackages = [ pkgs.proxychains-ng ]; };
    home = { pkgs, ... }: [ { home.packages = [ pkgs.proxychains-ng ]; } ];
  }
  {
    name = "obs";
    description = "OBS with Vulkan capture";
    platforms = [ "linux" ];
  }
  {
    name = "googleChrome";
    description = "Google Chrome";
    home = { pkgs, lib, ... }: [
      { home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.google-chrome ]; }
    ];
    darwin = { lib, ... }: {
      my.darwin.homebrew.enable = lib.mkDefault true;
      homebrew.casks = [ "google-chrome" ];
    };
  }
  {
    name = "firefox";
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
  }
  {
    name = "nomacs";
    description = "nomacs as the default image viewer with RAW support";
    platforms = [ "linux" ];
    home = { pkgs, lib, ... }: [
      {
        home.packages = [ pkgs.nomacs ];
        xdg.mimeApps = {
          enable = true;
          defaultApplications = lib.genAttrs [
            "image/avif"
            "image/bmp"
            "image/gif"
            "image/heic"
            "image/heif"
            "image/jpeg"
            "image/jxl"
            "image/png"
            "image/tiff"
            "image/webp"
            "image/x-eps"
            "image/x-ico"
            "image/x-portable-bitmap"
            "image/x-portable-graymap"
            "image/x-portable-pixmap"
            "image/x-xbitmap"
            "image/x-xpixmap"
          ] (_: lib.mkDefault "org.nomacs.ImageLounge.desktop");
        };
      }
    ];
  }
  {
    name = "tomat";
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
  }
  {
    name = "yazi";
    description = "the Yazi terminal file manager";
    home = _: [
      {
        programs.yazi = {
          enable = true;
          shellWrapperName = "y";
        };
      }
    ];
  }
  {
    name = "media";
    description = "mpv and FFmpeg";
    shared = { pkgs, ... }: {
      environment.systemPackages = [
        pkgs.mpv
        pkgs.ffmpeg
      ];
    };
    home = { pkgs, ... }: [
      {
        home.packages = [
          pkgs.mpv
          pkgs.ffmpeg
        ];
      }
    ];
  }
]
++
  map
    (app: {
      name = app.name;
      description = app.description;
      platforms =
        app.platforms or [
          "linux"
          "darwin"
        ];
      home = { pkgs, ... }: [ { home.packages = app.packages pkgs; } ];
    })
    [
      {
        name = "gh";
        description = "GitHub CLI";
        packages = p: [ p.gh ];
      }
      {
        name = "virtManager";
        description = "virt-manager client (host provides libvirt)";
        platforms = [ "linux" ];
        packages = p: [ p.virt-manager ];
      }
      {
        name = "blueman";
        description = "Blueman client (host provides Bluetooth services)";
        platforms = [ "linux" ];
        packages = p: [ p.blueman ];
      }
      {
        name = "wine";
        description = "Wine with Winetricks";
        platforms = [ "linux" ];
        packages = p: [
          p.wineWow64Packages.stable
          p.winetricks
        ];
      }
      {
        name = "prismlauncher";
        description = "Prism Launcher for Minecraft";
        platforms = [ "linux" ];
        packages = p: [ p.prismlauncher ];
      }
      {
        name = "zLibrary";
        description = "Z-Library desktop client";
        platforms = [ "linux" ];
        packages = p: [ p.z-library-desktop ];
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
        packages = p: [ (p.callPackage ./wemeet { }) ];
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
++ map (agent: {
  name = agent.name;
  description = agent.description;
  platforms =
    agent.platforms or [
      "linux"
      "darwin"
    ];
  home =
    {
      inputs ? { },
      pkgs,
      ...
    }:
    [
      {
        home.packages = [
          inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.${agent.package}
        ];
      }
    ];
}) agents

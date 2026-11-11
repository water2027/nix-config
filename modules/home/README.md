# 独立 Home Manager 用户配置

`default.nix` 是完整用户层入口，包含共享应用、Nixvim 和其他用户功能。
普通 Linux 示例在 `machines/generic-linux/home.nix`。通过 `extraSpecialArgs`
传入本仓库的 `inputs`；VS Code 使用 flake 的 `mkPkgs` 提供的扩展 overlay。

非 NixOS Linux 使用 `homeConfigurations.generic-linux`。选中的用户软件、字体、
配置及用户服务由 Nix/Home Manager 安装；无需先用发行版包管理器安装这些应用。
系统驱动、系统服务、权限与登录集成由宿主发行版提供。NixOS 和 Darwin 继续使用
原有的 `modules/features` 入口及软件安装方式。

首次使用先在 `flake.nix` 的 `generic-linux` 入口修改 `username` 和架构，并确认
示例中的主目录路径。安装 Nix、启用 `nix-command flakes` 后，在仓库根目录执行：

```sh
nix build '.#homeConfigurations.generic-linux.activationPackage'
./result/activate
. "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
```

之后修改开关并运行：

```sh
home-manager switch -b hm-backup --flake '.#generic-linux'
```

若未使用 Home Manager 管理 shell，应在自己的 shell 启动配置中加载上述
`hm-session-vars.sh`，并让图形登录会话也加载 Nix 和 Home Manager 的环境。

所有开关默认关闭。示例入口保留 Nixvim、gh、Yazi 和 Home Manager CLI，
其他开关已经列出，将所需项目的 `false` 改成 `true` 即可。

| 开关（均以 `my.` 开头、`.enable` 结尾） | 内容 |
| --- | --- |
| `editors.nixvim` | Nixvim 和现有 Neovim 配置 |
| `editors.emacs` | Emacs、插件、Lisp 配置与辅助工具 |
| `editors.vscode` | VS Code、扩展和多个 profile |
| `shell.zsh` | 宿主 Zsh 的配置、补全、语法高亮、代理函数 |
| `shell.fzf` / `shell.starship` / `shell.zoxide` | Shell 工具及集成 |
| `development.node` | fnm、pnpm 与路径设置 |
| `development.python` / `development.nil` | Python / nil |
| `development.direnv` | direnv 与 nix-direnv |
| `home.tools` | fastfetch、btop、rg、fd、bat、eza、lazygit 与别名 |
| `home.baseTools` | Vim、wget、curl、sops、ssh-to-age 和压缩工具，Linux 另含 unrar |
| `home.manager` | Home Manager CLI |
| `home.xdg` | XDG 用户目录 |
| `fonts.maple` | Maple Mono NF CN 字体与 fontconfig |
| `fonts.cjk` | Noto 字体包与中文 fontconfig 偏好 |
| `desktop.fcitx` | Fcitx5、Rime Ice、主题和用户环境变量 |
| `desktop.theme` | Colloid GTK 主题、Papirus 图标与深色偏好 |
| `desktop.cursor` | Nordzy 光标 |
| `desktop.xfce` | 已有 XFCE 会话的外观、快捷键与 rofi |
| `desktop.thunar` | Thunar、归档/卷管理/媒体标签插件、File Roller 和 MIME 默认值 |
| `desktop.sessions.hyprland` / `desktop.sessions.niri` | 宿主合成器的用户配置及所选 profile 的用户软件；不安装合成器 |
| `network.wireguardTools` | WireGuard 命令行工具；接口和网络由宿主管理 |
| `secrets.sshIdentity` | 链接宿主已提供的 SSH 私钥，可选写入公钥 |
| `apps.<名称>` | 见 `apps/README.md` 和 `apps/catalog.nix` |

`my.apps.virtManager.enable`、`my.apps.blueman.enable` 可单独安装虚拟机和蓝牙管理
客户端；宿主分别提供 libvirt、BlueZ 等服务以及访问权限，不会由用户开关安装系统服务。

例如：

```nix
my.shell.zsh.enable = true;
my.shell.starship.enable = true;
my.development.node.enable = true;
my.development.direnv.enable = true;
my.fonts.maple.enable = true;
```

普通 Linux 的 Zsh 本体由宿主发行版安装；`my.shell.zsh.enable` 仅通过 Home Manager
管理配置和插件，不会修改宿主账户的默认 shell。NixOS/nix-darwin 仍由 Nix 安装 Zsh。
Zsh 根据实际启用的 Emacs 和 Node 配置添加联动。
独立入口不部署系统 SOPS 私钥，也不会生成依赖该私钥的 SOPS 别名。

输入法环境需要由宿主图形会话加载；若发行版已运行输入法，应避免重复启动。
`desktop.xfce` 只提供用户配置，XFCE 会话由宿主发行版安装。

## 普通 Linux 的桌面选择

直接修改 `machines/generic-linux/home.nix` 中已有的开关，例如：

```nix
my.desktop.sessions.hyprland = {
  enable = true;
  profile = "noctalia";
};
my.desktop.sessions.niri.enable = false;
my.desktop.theme.enable = true;
my.desktop.cursor.enable = true;
```

示例预置了 `classic`（自动启动 Waybar 等独立组件）、`noctalia` 和 `dms` 三个 profile。
Hyprland、Niri、XWayland/Xwayland Satellite、Portal 和合成器会话服务均由宿主发行版
安装。开关仅生成合成器用户配置，并由 Nix 安装 profile 选中的用户软件。
Hyprland 和 Niri 可以同时启用；它们的后台组件分别绑定各自会话。
使用宿主的桌面启动入口，Niri 应通过宿主的 `niri-session` / `niri.service` 启动，
以带起绑定到该服务的用户组件。Hyprland 的配置会启动 HM 提供的
`hyprland-session.target` 以管理组件，不安装或替换宿主的合成器启动服务。

控制命令默认调用 `/usr/bin/hyprctl` 和 `/usr/bin/niri`；若宿主安装在其他路径，设置：

```nix
my.desktop.hostCommands.hyprctl = "/absolute/host/path/hyprctl";
my.desktop.hostCommands.niri = "/absolute/host/path/niri";
```

宿主 Hyprland 需支持当前配置使用的 Lua 格式；Niri 配置由宿主版本校验，例如运行
`niri validate --config ~/.config/niri/config.kdl`。独立入口不使用 Nix 的 Niri 做构建期校验。

组合规则与 NixOS 相同，使用 `my.desktop.profiles.<名称>.providers` 和 `panels`
选择组件。`classic` 的截图 provider 为 `grim`，供 Hyprland 使用；Niri 使用
classic 时将该 profile 的 `providers.screenshot` 改为 `"niri"`，或另建一个 profile。
例如在 classic 中关闭剪贴板和墙纸服务：

```nix
my.desktop.profiles.classic.providers = {
  clipboard = null;
  wallpaper = null;
};
```

Noctalia 和 DMS 的剪贴板、墙纸、锁屏、空闲管理是整体组件，不能按此方式拆开。
终端与文件管理器由 profile 自动启用 Kitty 和 Thunar；不用桌面 profile 时也可以
单独设置 `my.apps.kitty.enable` 和 `my.desktop.thunar.enable`。原有的合成器配置
通过 `wayland.windowManager.hyprland.settings` / `wayland.windowManager.niri.settings`
继续覆盖，例如设置显示器缩放。`my.desktop.defaultSession` 属于宿主登录管理器
设置，独立 Home Manager 不会替宿主设置默认会话。

| 宿主需要提供的部分 | 使用场景 |
| --- | --- |
| 图形驱动、logind/seat 权限、D-Bus、systemd 用户会话 | 合成器、图形应用与桌面后台服务 |
| Hyprland/Niri、XWayland、登录管理器和系统会话入口 | 使用发行版安装的桌面会话，并加载 Nix 用户软件的环境 |
| PipeWire/WirePlumber、音频服务 | 音量控制、媒体和屏幕共享 |
| Polkit 服务和相应权限 | 桌面提权；用户认证代理可由 profile 安装 |
| GVfs、UDisks、缩略图服务 | Thunar 的挂载、回收站、缩略图等功能 |
| 屏幕锁所需的 PAM 配置 | hyprlock、Noctalia、DMS 锁屏；DMS 使用 `dankshell` PAM 服务 |
| Portal 基础设施与所需后端 | 文件选择、屏幕共享；Hyprland 和 Niri 均使用宿主 Portal |
| UPower、power-profiles-daemon、蓝牙和网络服务 | 面板中对应的系统功能 |

`targets.genericLinux.enable` 已启用，包含锁定版本 Home Manager 的 GPU 兼容支持。
首次激活或驱动更新后，如 Home Manager 提示运行 `sudo /nix/store/.../bin/non-nixos-gpu-setup`，
需由用户按提示完成这一步宿主集成。宿主仍需安装驱动；专有 NVIDIA 的用户态驱动版本需要与宿主内核驱动匹配，相关选项
见 [Home Manager GPU 文档](https://home-manager.dev/manual/unstable/usage/gpu-non-nixos.html)。
这些配置已做 Nix 求值验证，实际图形会话还取决于目标发行版的上述系统集成。

## 可选的 SSH 身份文件

普通 Linux 不部署系统 SOPS 密钥。需要链接已由宿主或其他工具提供的私钥时：

```nix
my.secrets.sshIdentity = {
  enable = true;
  source = "/absolute/path/to/existing/ssh_key";
  publicKey = "ssh-ed25519 ..."; # 可省略
};
```

`source` 必须是绝对路径字符串，目标文件应已存在且权限正确；私钥通过外部符号链接
使用，不会复制进 Nix store。无需此功能时保持关闭，原有 `~/.ssh` 仍可自行维护。

用户层开关由 `feature.nix` 包装现有叶子配置模块。其 `modules` 只能包含返回
Home Manager 配置属性的文件；不能包含 `imports` 或 `options`。系统入口继续
使用 `modules/features`，因此这些新增开关不会改变现有机器的功能选择。

验证用户配置（含全关隔离、全开激活包、独立 Shell 与系统 Shell 联动）：

```sh
nix eval --offline --impure --json --expr 'import ./tests/home/eval.nix { flake = builtins.getFlake ("path:" + toString ./.); }'
nix eval --offline --impure --json --expr 'import ./tests/home/desktop.nix { flake = builtins.getFlake ("path:" + toString ./.); scenario = "hyprland"; }'
```

桌面测试可选 `off`、`hyprland`、`niri`、`noctalia`、`dms`、`both` 场景。

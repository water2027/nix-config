# 独立 Home Manager 用户配置

`default.nix` 是完整用户层入口，包含共享应用、Nixvim 和其他用户功能。
普通 Linux 示例在 `machines/generic-linux/home.nix`。通过 `extraSpecialArgs`
传入本仓库的 `inputs`；VS Code 使用 flake 的 `mkPkgs` 提供的扩展 overlay。

所有开关默认关闭。示例入口保留 Nixvim、gh、Yazi 和 Home Manager CLI，
其他开关已经列出，将所需项目的 `false` 改成 `true` 即可。

| 开关（均以 `my.` 开头、`.enable` 结尾） | 内容 |
| --- | --- |
| `editors.nixvim` | Nixvim 和现有 Neovim 配置 |
| `editors.emacs` | Emacs、插件、Lisp 配置与辅助工具 |
| `editors.vscode` | VS Code、扩展和多个 profile |
| `shell.zsh` | Zsh、补全、语法高亮、代理函数 |
| `shell.fzf` / `shell.starship` / `shell.zoxide` | Shell 工具及集成 |
| `development.node` | fnm、pnpm 与路径设置 |
| `development.python` / `development.nil` | Python / nil |
| `development.direnv` | direnv 与 nix-direnv |
| `home.tools` | fastfetch、btop、rg、fd、bat、eza、lazygit 与别名 |
| `home.manager` | Home Manager CLI |
| `home.xdg` | XDG 用户目录 |
| `fonts.maple` | Maple Mono NF CN 字体与 fontconfig |
| `fonts.cjk` | Noto 字体包与中文 fontconfig 偏好 |
| `desktop.fcitx` | Fcitx5、Rime Ice、主题和用户环境变量 |
| `desktop.theme` | Colloid GTK 主题、Papirus 图标与深色偏好 |
| `desktop.cursor` | Nordzy 光标 |
| `desktop.xfce` | 已有 XFCE 会话的外观、快捷键与 rofi |
| `apps.<名称>` | 见 `apps/README.md` 和 `apps/catalog.nix` |

例如：

```nix
my.shell.zsh.enable = true;
my.shell.starship.enable = true;
my.development.node.enable = true;
my.development.direnv.enable = true;
my.fonts.maple.enable = true;
```

Zsh 根据实际启用的 Emacs 和 Node 配置添加联动。安装 Zsh 不会修改宿主账户的
默认 shell。独立入口不部署系统 SOPS 私钥，也不会生成依赖该私钥的 SOPS 别名。

输入法环境需要由宿主图形会话加载；若发行版已运行输入法，应避免重复启动。
`desktop.xfce` 只提供用户配置，XFCE 会话由宿主发行版安装。
驱动、PAM、登录管理器及 Hyprland/Niri 的系统桌面组合仍由系统层管理。

用户层开关由 `feature.nix` 包装现有叶子配置模块。其 `modules` 只能包含返回
Home Manager 配置属性的文件；不能包含 `imports` 或 `options`。系统入口继续
使用 `modules/features`，因此这些新增开关不会改变现有机器的功能选择。

验证用户配置（含全关隔离、全开激活包、独立 Shell 与系统 Shell 联动）：

```sh
nix eval --offline --impure --json --expr 'import ./tests/home/eval.nix { flake = builtins.getFlake ("path:" + toString ./.); }'
```

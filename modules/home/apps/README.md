# 共用应用配置

`catalog.nix` 是 NixOS、nix-darwin 和独立 Home Manager 共用的应用列表。

- 系统配置通过 `modules/features/apps.nix` 转发 `my.apps.*.enable`，现有机器配置无需修改。
- 独立 Home Manager 导入本目录，在用户配置中直接设置同名开关。
- `home` 返回 Home Manager **配置属性集**的列表，不要在其中放 `imports` 或 `options`。
- 需要额外模块时，在 `default.nix` 中静态导入，模块内部用 `lib.mkIf config.my.apps.<name>.enable` 控制配置。选项定义可以保持无条件声明。
- `shared`、`nixos` 和 `darwin` 是系统配置，仅系统入口执行；独立入口所需的软件包和设置必须在用户层提供。
- `platforms` 默认是 `[ "linux" "darwin" ]`，启用不支持的平台会触发断言。

启用编码 Agent 时，需要通过 Home Manager 的 `extraSpecialArgs` 传入包含 `llm-agents` 的 `inputs`；仓库提供的三个入口都已经配置。

## 添加普通应用

在 `catalog.nix` 中与 `gh` 等软件包条目并列添加：

```nix
{
  name = "hello";
  description = "GNU Hello";
  packages = p: [ p.hello ];
}
```

随后在对应机器配置中设置 `my.apps.hello.enable = true;`。两种入口都会自动获得这个开关。

## 在普通 Linux 上使用

示例入口为 `homeConfigurations."water@generic-linux"`。先安装 Nix 并启用 `nix-command flakes`，然后：

1. 在 `flake.nix` 的该入口设置用户名和架构（例如 `aarch64-linux`）。
2. 在 `machines/generic-linux/home.nix` 选择应用；如主目录不是 `/home/<用户名>`，同步修改路径。
3. 在仓库根目录执行：

```sh
nix build '.#homeConfigurations."water@generic-linux".activationPackage'
./result/activate
. "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
```

后续使用：

```sh
home-manager switch --flake '.#water@generic-linux'
```

如果没有通过 Home Manager 管理 shell，需要在 shell 启动配置中加载上述 `hm-session-vars.sh`。此入口默认启用 gh、Yazi、Nixvim 和 Home Manager CLI，可直接增加其他应用开关。

完整用户层入口为 `modules/home/default.nix`，还提供编辑器、Shell、开发工具、字体、主题和输入法等开关，见 [用户配置说明](../README.md)。

Git 和 Proxychains 的现有个人设置包含本地代理地址；在另一台机器启用前按实际环境调整。`home.stateVersion` 表示兼容基线，不需要随软件更新而修改。

普通 Linux 入口不导入 NixOS 系统配置，也不依赖 `osConfig`。驱动和系统服务仍由宿主发行版管理。

## 验证

```sh
nix eval --impure --json --expr 'import ./tests/apps/eval.nix { flake = builtins.getFlake (toString ./.); }'
```

该检查覆盖关闭应用时的配置隔离、独立入口安装、系统开关转发及平台限制。

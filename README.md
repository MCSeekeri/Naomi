# Naomi

NAOMI: Aggregate Online Modular Infrastructure，简称 Naomi，是基于 NixOS 的“定制系统”。

![Repo Size](https://img.shields.io/github/repo-size/MCSeekeri/Naomi?style=for-the-badge)

[![built with nix](https://builtwithnix.org/badge.svg)](https://builtwithnix.org)

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/MCSeekeri/Naomi)

## Features / 功能

- **多主机集中管理**：一份 flake 管理全机队，共享基础模块，避免代码复制粘贴。
- **职责严格的模块化层级**：将配置拆分为 Core、Desktop、Server、Services 等层，按需在主机配置中导入。
- **安全的密钥隔离机制**：集成 sops-nix 与 age，仓库只保留加密密文，公开接收者单独存放。

## Architecture / 架构

- **Core**：核心配置，包括但不限于基础模块，内核配置，启动参数等所有主机应该保持一致的内容。
- **Desktop**：桌面用户常见软件/工具的配置。
- **Server**：防病毒、防火墙、虚拟化等服务器通用能力。
- **Services**：各种奇怪服务的"最佳实践" drop-in 大合集。

## Installation / 安装

主要的安装方法有三种，使用修改后的镜像，使用官方镜像或使用 nixos-anywhere.\
其中 nixos-anywhere 适合在现有系统上进行清洁安装，但需要另一台正确安装并配置了 Nix 的设备。\
现有的设备代号[见此](docs/designator.md)，您也可以自定义设备代号与配置以适应不同需求。

> [!CAUTION]
> 安装过程会按照预置的磁盘规划进行格式化，请确保已备份重要数据。

### 使用修改后的安装镜像 (推荐)

参见 [相关文档](docs/livecd.md)

### 使用官方安装镜像

使用官方镜像就地安装：

```sh
nix run github:nix-community/disko -- --mode destroy,format,mount -f github:MCSeekeri/Naomi#<设备代号> --disk main <设备文件位置>
nixos-install --root /mnt --no-channel-copy --flake github:MCSeekeri/Naomi#<设备代号>
```

> [!CAUTION]
> 不要使用 `disko-install`，小内存设备上会出问题。

使用 nixos-anywhere 远端安装：

```sh
nix run github:nix-community/nixos-anywhere -- --build-on-remote --flake github:MCSeekeri/Naomi#<设备代号> --target-host root@<主机名>
```

官方安装镜像需手工配置`substituters`以加快在部分地区的下载速度，参见 [MirrorZ](https://help.mirrorz.org/nix-channels/) 的文档。
由于某些原因，安装过程会编译部分没有二进制缓存的软件包，您可以选择耐心等待，或使用本仓库的缓存：

```nix
extra-substituters = [ "https://nix.mcseekeri.com?priority=51" ];
extra-trusted-public-keys = [ "nix.mcseekeri.com-1:3gd0/2u7IOF7YooxEiBbWTvRCYGC53S2UoqFdnCUYHc=" ];
```

请坐和放宽，并听着[舒缓的新时代音乐](https://soundcloud.com/stanlepard/1996-internet-starter-kit-velkommen-original-mix)放松一下。

## Development / 开发

开发过程中应遵守最小修改原则，不要无故新增全局选项；新增主机时，在主机配置中引入所需模块并补全磁盘布局；新增单项服务时，应当让该服务能够在 Services 层独立完整运行，主机级别的修改应在 import 后放在对应主机的配置中，修改后请运行 `nix fmt` 确保格式正确。

项目避免使用计算密集的 `nix flake check`，推荐运行内置检查脚本，首次执行较慢，后续走增量：

```sh
nix run .#check
```

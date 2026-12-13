# HMCL AppImage

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Latest release](https://img.shields.io/github/v/release/TheOninesixY/HMCL-AppImage)](../../releases/latest)
[![Build](https://img.shields.io/github/actions/workflow/status/TheOninesixY/HMCL-AppImage/hmcl_appimage_Release.yml)](../../actions/workflows/hmcl_appimage_Release.yml)

把 [HMCL (Hello Minecraft! Launcher)](https://github.com/HMCL-dev/HMCL) 打包成开箱即用的 AppImage：内置 JDK 21，下载后无需额外安装 Java 即可运行。

> 本项目 Fork 自 [**mcxiaochenn/HMCL-AppImage**](https://github.com/mcxiaochenn/HMCL-AppImage)，在其基础上改为定时检查上游版本、按上游 tag 自动发布 Release，并补充了本地构建脚本。

## 目录

- [功能特点](#功能特点)
- [下载与安装](#下载与安装)
- [更新 AppImage](#更新-appimage)
- [本地构建](#本地构建)
- [仓库结构](#仓库结构)
- [工作流说明](#工作流说明)
- [许可证](#许可证)
- [来源](#来源)

## 功能特点

- **每日自动检查**：每天 UTC 00:00（北京时间 08:00）检查 [HMCL-dev/HMCL](https://github.com/HMCL-dev/HMCL) 的最新正式版 tag。
- **有新版本才构建**：只有本仓库还没有对应 tag 的 Release 时才构建并发布；已是最新版本时直接跳过。
- **tag 与上游一致**：上游发布 `v3.17.3`，本仓库的 Release tag 同样是 `v3.17.3`。
- **双架构**：每个版本同时提供 x86_64 与 arm64 两个 AppImage。
- **增量更新**：AppImage 内嵌 `gh-releases-zsync` 更新信息，发布时同时提供 `.zsync`，可用 AppImageUpdate 增量更新。
- **SHA-256 校验**：Release 简介中列出每个文件的 SHA-256。
- **应用元数据**：包含 AppStream 元数据，便于软件中心识别。
- **开箱即用**：AppImage 内置 Azul Zulu JDK 21。
- **手动触发**：可在 Actions 页面随时手动运行，手动运行同样遵循“有该 tag 才构建”的规则。
- **本地构建**：提供 `script/build.sh`，可在本地复现构建流程。

## 下载与安装

前往本仓库的 [Releases](../../releases) 页面，按本机 CPU 架构下载对应文件。可以用 `uname -m` 确认架构：

| 文件名 | 适用架构 |
| --- | --- |
| `HMCL-<版本>-x86_64.AppImage` | 常见的 Intel / AMD 电脑（`uname -m` 显示 `x86_64`） |
| `HMCL-<版本>-arm64.AppImage` | ARM64 设备，如树莓派、部分 ARM 笔记本（`uname -m` 显示 `aarch64`） |

下载后赋予执行权限并运行：

```bash
chmod +x HMCL-3.17.3-x86_64.AppImage
./HMCL-3.17.3-x86_64.AppImage
```

如果系统没有 FUSE（例如部分容器或较新的发行版），改用解包运行模式：

```bash
./HMCL-3.17.3-x86_64.AppImage --appimage-extract-and-run
```

arm64 版使用对应架构的 Zulu JDK 21，HMCL 官方对 Linux ARM64 提供完整支持。

Release 简介中附有每个文件的 SHA-256，下载后可以这样比对：

```bash
sha256sum HMCL-3.17.3-x86_64.AppImage
```

### 推荐使用 GearLever 管理 AppImage

推荐使用 [**GearLever**](https://github.com/mijorus/gearlever) 管理下载的 AppImage：

- 一键把 AppImage 集成到应用菜单，显示图标，像普通程序一样启动；
- 集中管理所有 AppImage 文件；
- 方便地在版本更新时替换旧文件；
- 能读取 AppImage 内嵌的更新信息，方便发现新版本。

从 Flathub 安装：

```bash
flatpak install flathub it.mijorus.gearlever
```

安装后直接把下载的 AppImage 拖进 GearLever 窗口，点击集成即可。也可以使用其命令行：

```bash
flatpak run it.mijorus.gearlever --integrate HMCL-3.17.3-x86_64.AppImage
```

## 更新 AppImage

从本仓库下载的 AppImage 内嵌了 `gh-releases-zsync` 更新信息，可以用 [AppImageUpdate](https://github.com/AppImageCommunity/AppImageUpdate/releases) 检查并增量更新：

```bash
./appimageupdatetool-x86_64.AppImage HMCL-3.17.3-x86_64.AppImage
```

更新时只下载有变化的数据块，不会重新下载整个文件。也可以直接到 [Releases](../../releases) 下载新版本手动替换。

更新信息是在构建时写入的。在此功能加入之前构建的旧文件不包含它，需要手动下载一次新版本，之后才能通过 AppImageUpdate 更新。

## 本地构建

脚本会读取上游最新正式版（或你指定的 tag），下载 JDK 和 `HMCL.jar`，在 `build/` 目录中生成 AppImage，不会发布任何内容。

```bash
# 构建上游最新正式版
bash script/build.sh

# 构建指定 tag
bash script/build.sh v3.17.3
```

产物位于 `build/dist/HMCL-<版本>-<架构>.AppImage`（架构为 `x86_64` 或 `arm64`）。脚本按本机架构自动选择 JDK 和 appimagetool；下载内容缓存在 `build/cache/`，重复构建不会重复下载（该目录已被 `.gitignore` 忽略）。若系统安装了 `zsyncmake`（来自 `zsync` 包），构建时还会在 AppImage 旁生成 `.zsync` 文件；脚本会写入指向本仓库 Releases 的更新信息。

依赖：`bash`、`curl`、`jq`、`tar`；`axel` 可选（存在时用于下载 JDK）；`zsync` 可选（提供 `zsyncmake`，用于生成 `.zsync`）；系统没有安装 `appimagetool` 时会自动下载到 `build/cache/`。

## 仓库结构

| 路径 | 说明 |
| --- | --- |
| `.github/workflows/hmcl_appimage_Release.yml` | 每日检查上游版本并构建、发布 Release 的工作流 |
| `script/build.sh` | 本地构建脚本 |
| `HMCL.AppDir/AppRun` | AppImage 启动入口 |
| `HMCL.AppDir/org.jackhuang.hmcl.desktop` | desktop 文件 |
| `HMCL.AppDir/usr/share/metainfo/org.jackhuang.hmcl.appdata.xml` | AppStream 元数据 |
| `CLAUDE.md` | 项目维护约定 |

## 工作流说明

1. `check` 作业：取上游最新正式版 Release，得到 tag 与 `.jar` 下载地址，再检查本仓库是否已有同名 tag 的 Release。
2. `build` 作业：仅在上一步判定需要构建时运行，用矩阵分别在 x86_64 和 arm64 的 runner 上构建，产物为 `HMCL-<版本>-x86_64.AppImage` 与 `HMCL-<版本>-arm64.AppImage`；构建时嵌入更新信息，并在有 `zsyncmake` 时生成对应的 `.zsync`。
3. `publish` 作业：收集两个架构的 AppImage 与 `.zsync`，生成含 SHA-256 的发布说明，以与上游相同的 tag 发布到同一个 Release。

工作流需要 `contents: write` 权限（已在文件内声明）。若本仓库是 Fork，请确认 Actions 中该工作流处于启用状态。

## 许可证

本项目采用 MIT 许可证，详见 [LICENSE](LICENSE)。

## 来源

- Fork 自 [mcxiaochenn/HMCL-AppImage](https://github.com/mcxiaochenn/HMCL-AppImage)
- 本项目使用 Claude Code 辅助编写

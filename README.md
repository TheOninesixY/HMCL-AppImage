# HMCL AppImage

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

把 [HMCL (Hello Minecraft! Launcher)](https://github.com/HMCL-dev/HMCL) 打包成开箱即用的 AppImage：内置 JDK 21 与中文字体，下载后无需额外安装 Java 即可运行。

> 本项目 Fork 自 [**mcxiaochenn/HMCL-AppImage**](https://github.com/mcxiaochenn/HMCL-AppImage)，在其基础上改为定时检查上游版本、按上游 tag 自动发布 Release，并补充了本地构建脚本。

## 功能特点

- **每日自动检查**：每天 UTC 00:00（北京时间 08:00）检查 [HMCL-dev/HMCL](https://github.com/HMCL-dev/HMCL) 的最新正式版 tag。
- **有新版本才构建**：只有本仓库还没有对应 tag 的 Release 时才构建并发布；已是最新版本时直接跳过。
- **tag 与上游一致**：上游发布 `v3.17.3`，本仓库的 Release tag 同样是 `v3.17.3`，产物为 `HMCL-3.17.3.AppImage`。
- **开箱即用**：AppImage 内置 Azul Zulu JDK 21 与文泉驿正黑字体。
- **手动触发**：可在 Actions 页面随时手动运行，手动运行同样遵循“有该 tag 才构建”的规则。
- **本地构建**：提供 `script/build.sh`，可在本地复现构建流程。

## 下载与安装

前往本仓库的 [Releases](../../releases) 页面，下载对应版本的 `HMCL-<版本>.AppImage`。

```bash
chmod +x HMCL-3.17.3.AppImage
./HMCL-3.17.3.AppImage
```

如果系统没有 FUSE（例如部分容器或较新的发行版），可以这样运行：

```bash
./HMCL-3.17.3.AppImage --appimage-extract-and-run
```

### 推荐使用 GearLever 管理 AppImage

推荐使用 [**GearLever**](https://github.com/mijorus/gearlever) 来管理下载的 AppImage：

- 一键把 AppImage 集成到应用菜单，显示图标，像普通程序一样启动；
- 集中管理所有 AppImage 文件；
- 方便地在版本更新时替换旧文件。

从 Flathub 安装：

```bash
flatpak install flathub it.mijorus.gearlever
```

安装后直接把 `HMCL-<版本>.AppImage` 拖进 GearLever 窗口，点击集成即可。也可以使用其命令行：

```bash
flatpak run it.mijorus.gearlever --integrate HMCL-3.17.3.AppImage
```

## 本地构建

脚本会读取上游最新正式版（或你指定的 tag），下载 JDK、字体和 `HMCL.jar`，在 `build/` 目录中生成 AppImage，不会发布任何内容。

```bash
# 构建上游最新正式版
script/build.sh

# 构建指定 tag
script/build.sh v3.17.3
```

产物位于 `build/dist/HMCL-<版本>.AppImage`。下载的 JDK、字体与 appimagetool 会缓存在 `build/cache/`，重复构建不会重复下载（该目录已被 `.gitignore` 忽略）。

依赖：`bash`、`curl`、`jq`、`tar`；`axel` 可选（存在时用于下载 JDK）；系统没有安装 `appimagetool` 时会自动下载到 `build/cache/`。

## 仓库结构

| 路径 | 说明 |
| --- | --- |
| `.github/workflows/hmcl_appimage_Release.yml` | 每日检查上游版本并构建、发布 Release 的工作流 |
| `.github/workflows/hmcl_appimage.yml.disable` | 旧版工作流，已禁用，仅作留档 |
| `script/build.sh` | 本地构建脚本 |
| `HMCL.AppDir/` | AppImage 的目录骨架（启动脚本、desktop 文件、图标） |

## 工作流说明

1. `check` 作业：取上游最新正式版 Release，得到 tag 与 `.jar` 下载地址，再检查本仓库是否已有同名 tag 的 Release。
2. `build` 作业：仅在上一步判定需要构建时运行，下载 JDK 21、文泉驿字体和 `HMCL.jar`，用 appimagetool 打包，然后以与上游相同的 tag 发布 Release。

工作流需要 `contents: write` 权限（已在文件内声明）。若本仓库是 Fork，请确认 Actions 中该工作流处于启用状态。

## 许可证

本项目采用 MIT 许可证，详见 [LICENSE](LICENSE)。

## 来源

- Fork 自 [mcxiaochenn/HMCL-AppImage](https://github.com/mcxiaochenn/HMCL-AppImage)
- 部分文案或代码来自 [DeepSeek](https://www.deepseek.com/) 与 [manus](https://manus.im/)

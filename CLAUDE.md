# 项目记忆

本文件是给后续 Claude 会话用的项目记忆，记录仓库里不容易从代码直接看出来的约定。修改前先确认与当前代码一致。

## 项目定位

把 [HMCL](https://github.com/HMCL-dev/HMCL) 打包成 AppImage 的 fork，源自 [mcxiaochenn/HMCL-AppImage](https://github.com/mcxiaochenn/HMCL-AppImage)。AppImage 内置 Azul Zulu JDK 21，提供 x86_64 与 arm64 两个架构。

## 发布规则

- 工作流 `.github/workflows/hmcl_appimage_Release.yml` 每天 UTC 00:00 检查 `HMCL-dev/HMCL` 的最新正式 Release。
- 只有本仓库还没有**同名 tag 的 Release** 时才构建；tag 与上游一致，例如 `v3.17.3`。
- 因此改动构建逻辑后，已有版本不会自动重建。要重建某个版本，必须先删除对应的 Release 和 tag，再手动触发工作流。
- 构建矩阵：`ubuntu-latest` + `x64` JDK 产出 `HMCL-<版本>-x86_64.AppImage`；`ubuntu-24.04-arm` + `aarch64` JDK 产出 `HMCL-<版本>-arm64.AppImage`。对外名称用 `arm64`，不用 `aarch64`。

## 构建工具链

- 使用 AppImageKit 13 的 `obsolete-appimagetool-<arch>.AppImage`，通过 `APPIMAGE_EXTRACT_AND_RUN=1` 运行。
- 构建时必须设置 `ARCH`（`x86_64` 或 `aarch64`）。
- 本地构建用 `script/build.sh`，产物在 `build/dist/`，下载缓存在 `build/cache/`。

## 更新信息

- 构建时通过 `appimagetool -u` 嵌入 `gh-releases-zsync|<owner>|<repo>|latest|HMCL-*-<架构>.AppImage.zsync`。
- 工作流里 owner/repo 取自 `GITHUB_REPOSITORY_OWNER` 与 `GITHUB_REPOSITORY`；本地脚本写死 `TheOninesixY/HMCL-AppImage`。
- appimagetool 只有在 PATH 中存在 `zsyncmake` 时才生成 `.zsync`，所以工作流先安装 `zsync` 包。`.zsync` 必须和 AppImage 一起上传到 Release，否则更新信息指向不存在的文件。
- 已发布但未带更新信息的旧版本不会自动获得该能力，只能手动下载新版本。

## AppStream 与 desktop 文件

- 元数据在 `HMCL.AppDir/usr/share/metainfo/org.jackhuang.hmcl.appdata.xml`，ID 必须是 rDNS（`org.jackhuang.hmcl`），且文件名必须与 ID 一致，否则 `appstreamcli` 校验失败。
- appimagetool 按根目录 desktop 文件名推断元数据文件名，所以根 desktop 文件命名为 `org.jackhuang.hmcl.desktop`，不能改回 `HMCL.desktop`，否则元数据不会被识别。
- `usr/share/applications/org.jackhuang.hmcl.desktop` 是指向根 desktop 文件的软链，供 `appstreamcli validate-tree` 找到 launchable。
- 校验命令：`appstreamcli validate-tree HMCL.AppDir`，应为 exit 0。

## 启动脚本

- `HMCL.AppDir/AppRun` 使用 `#!/bin/sh`，内容是纯 POSIX，不要引入 bash 专有语法。
- `HMCL.AppDir/usr/bin/HMCL` 负责定位内置 JDK 和 `HMCL.jar` 并 `exec java -jar`。

## 提交习惯

- 提交信息用简体中文。
- 不要提交 `build/`、根目录的 `HMCL-*.AppImage`、`HMCL.jar`、`zulu21.tar.gz`、`appimagetool`（已在 `.gitignore`）。

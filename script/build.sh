#!/usr/bin/env bash
#
# 本地构建 HMCL AppImage，用于测试 GitHub Actions 的构建流程。
#
# 用法:
#   script/build.sh              # 使用上游最新 Release
#   script/build.sh v3.17.3      # 指定上游 tag
#
# 产物:
#   build/dist/HMCL-<版本>-<架构>.AppImage（架构为 x86_64 或 arm64）
#
# 下载的 JDK 和 appimagetool 会缓存在 build/cache，重复构建不会重复下载。
#
# 依赖: bash、curl、jq、tar；axel 可选（有则用于下载 JDK）；
#       zsyncmake 可选（有则同时生成 .zsync 更新文件）；
#       appimagetool 未安装时会自动下载到 build/cache。

set -euo pipefail

UPSTREAM_REPO="HMCL-dev/HMCL"
APPIMAGE_REPO="TheOninesixY/HMCL-AppImage"
JDK_VERSION="zulu21.42.19-ca-jdk21.0.7"

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$REPO_ROOT/build"
CACHE_DIR="$BUILD_DIR/cache"
APP_DIR="$BUILD_DIR/HMCL.AppDir"
DIST_DIR="$BUILD_DIR/dist"

log() { printf '==> %s\n' "$*"; }
die() { printf '错误: %s\n' "$*" >&2; exit 1; }

for cmd in curl jq tar; do
  command -v "$cmd" > /dev/null 2>&1 || die "缺少依赖: $cmd"
done

case "$(uname -m)" in
  x86_64|amd64)
    ARCH_SUFFIX="x86_64"
    JDK_ARCH="x64"
    APPIMAGE_ARCH="x86_64"
    ;;
  aarch64|arm64)
    ARCH_SUFFIX="arm64"
    JDK_ARCH="aarch64"
    APPIMAGE_ARCH="aarch64"
    ;;
  *)
    die "不支持的架构: $(uname -m)（目前支持 x86_64 和 arm64）"
    ;;
esac

JDK_URL="https://cdn.azul.com/zulu/bin/${JDK_VERSION}-linux_${JDK_ARCH}.tar.gz"
APPIMAGETOOL_URL="https://github.com/AppImage/AppImageKit/releases/download/13/obsolete-appimagetool-${APPIMAGE_ARCH}.AppImage"

download() {
  local url="$1" out="$2"
  if command -v axel > /dev/null 2>&1; then
    axel -q -o "$out" "$url" || curl -fL --retry 3 -o "$out" "$url"
  else
    curl -fL --retry 3 -o "$out" "$url"
  fi
}

TAG="${1:-}"

if [ -n "$TAG" ]; then
  log "获取上游 tag $TAG 的信息"
  RELEASE_JSON="$(curl -fsSL "https://api.github.com/repos/$UPSTREAM_REPO/releases/tags/$TAG")" \
    || die "无法获取上游 tag $TAG，请确认 tag 是否存在"
else
  log "获取上游最新 Release"
  RELEASE_JSON="$(curl -fsSL "https://api.github.com/repos/$UPSTREAM_REPO/releases/latest")" \
    || die "无法获取上游最新 Release"
fi

TAG="$(jq -r '.tag_name // empty' <<< "$RELEASE_JSON")"
JAR_URL="$(jq -r '[.assets[]? | select(.name | endswith(".jar"))][0].browser_download_url // empty' <<< "$RELEASE_JSON")"

if [ -z "$TAG" ] || [ -z "$JAR_URL" ]; then
  die "上游 Release 里没有找到 tag 或 .jar 资产"
fi

VERSION="${TAG#v}"
OUTPUT="$DIST_DIR/HMCL-$VERSION-$ARCH_SUFFIX.AppImage"

log "版本: $TAG（$ARCH_SUFFIX）"
mkdir -p "$CACHE_DIR" "$DIST_DIR"

JDK_ARCHIVE="$CACHE_DIR/zulu21-$JDK_ARCH.tar.gz"
if [ ! -s "$JDK_ARCHIVE" ]; then
  log "下载 JDK 21（$JDK_ARCH）"
  download "$JDK_URL" "$JDK_ARCHIVE"
fi

if command -v appimagetool > /dev/null 2>&1; then
  APPIMAGETOOL="$(command -v appimagetool)"
else
  APPIMAGETOOL="$CACHE_DIR/appimagetool-$APPIMAGE_ARCH"
  if [ ! -s "$APPIMAGETOOL" ]; then
    log "下载 appimagetool（$APPIMAGE_ARCH）"
    download "$APPIMAGETOOL_URL" "$APPIMAGETOOL"
  fi
  chmod +x "$APPIMAGETOOL"
fi

log "准备 AppDir"
rm -rf "$APP_DIR"
cp -a "$REPO_ROOT/HMCL.AppDir" "$APP_DIR"
mkdir -p "$APP_DIR/usr/lib/jdk" "$APP_DIR/usr/share/java"

log "解压 JDK 21"
tar -xzf "$JDK_ARCHIVE" -C "$APP_DIR/usr/lib/jdk" --strip-components=1

log "下载 HMCL $TAG 的 .jar"
download "$JAR_URL" "$APP_DIR/usr/share/java/HMCL.jar"

log "打包 AppImage"
UPDATE_INFO="gh-releases-zsync|${APPIMAGE_REPO%%/*}|${APPIMAGE_REPO#*/}|latest|HMCL-*-$ARCH_SUFFIX.AppImage.zsync"
ARCH="$APPIMAGE_ARCH" APPIMAGE_EXTRACT_AND_RUN=1 \
  "$APPIMAGETOOL" -u "$UPDATE_INFO" "$APP_DIR" "$OUTPUT"

log "完成: $OUTPUT"

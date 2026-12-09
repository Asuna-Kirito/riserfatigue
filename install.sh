#!/bin/sh
# RiserFatigue（深海立管环焊缝缺口应力疲劳分析软件）Linux 安装脚本
#
#   curl -fsSL https://raw.githubusercontent.com/Asuna-Kirito/riserfatigue/main/install.sh | sh
#   sh install.sh [--version 1.3.1] [--prefix ~/.local] [--file 已下载的.tar.gz] [--dry-run]
#   sh install.sh --uninstall [--purge]
#
# 装到 ~/.local/opt/riserfatigue/<版本>，不需要 root。命令 riserfatigue 打开界面，
# riserfatigue run --model … --load … 不开界面计算（没有图形桌面的服务器也能用）。
# 升级时把旧版本中的项目、结果、报告、设置复制到新版本；旧版本文件夹保留，确认无误后可以删除。
# --uninstall 删除命令和菜单项，保留程序文件夹中的数据；加 --purge 连同程序文件夹一起删除。
set -eu

REPO="Asuna-Kirito/riserfatigue"
NAME="深海立管环焊缝缺口应力疲劳分析软件"
PREFIX="${HOME}/.local"
VER=""
FILE=""
DRY=0
UNINSTALL=0
PURGE=0

while [ $# -gt 0 ]; do
  case "$1" in
    --version) VER="${2#v}"; shift 2 ;;
    --prefix) PREFIX="$2"; shift 2 ;;
    --file) FILE="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --purge) PURGE=1; shift ;;
    -h|--help) sed -n '2,12p' "$0"; exit 0 ;;
    *) echo "未知参数：$1（--help 查看用法）" >&2; exit 2 ;;
  esac
done

ROOT="$PREFIX/opt/riserfatigue"
BIN="$PREFIX/bin/riserfatigue"
DESK="$PREFIX/share/applications/riserfatigue.desktop"

say() { printf '%s\n' "$*"; }
die() { printf '错误：%s\n' "$*" >&2; exit 1; }

if [ "$UNINSTALL" = 1 ]; then
  rm -f "$BIN" "$DESK"
  if [ "$PURGE" = 1 ]; then
    rm -rf "$ROOT"
    say "已卸载，并删除了 $ROOT（含其中的项目和结果）。"
  else
    say "已删除命令 riserfatigue 和菜单项。程序和数据仍在 $ROOT，不需要时可删除该文件夹（或加 --purge 重新运行）。"
  fi
  exit 0
fi

[ "$(uname -s)" = "Linux" ] || die "这个脚本只用于 Linux；Windows 请下载 Release 中的安装包 exe。"
case "$(uname -m)" in
  x86_64|amd64) ;;
  *) die "只提供 x86-64 版本，当前处理器为 $(uname -m)。" ;;
esac
if command -v ldd >/dev/null 2>&1; then
  g=$(ldd --version 2>/dev/null | head -n1 | grep -o '[0-9]\+\.[0-9]\+$' || true)
  if [ -n "$g" ]; then
    maj=${g%%.*}; min=${g#*.}
    if [ "$maj" -lt 2 ] || { [ "$maj" -eq 2 ] && [ "$min" -lt 35 ]; }; then
      die "需要 glibc 2.35 及以上（Ubuntu 22.04、Debian 12 及更新），当前为 $g。"
    fi
  fi
fi

fetch() {   # fetch URL 输出文件（输出文件为 - 时写到标准输出）
  if command -v curl >/dev/null 2>&1; then
    if [ "$2" = "-" ]; then curl -fsSL "$1"; else curl -fL --progress-bar -o "$2" "$1"; fi
  elif command -v wget >/dev/null 2>&1; then
    if [ "$2" = "-" ]; then wget -qO- "$1"; else wget -q --show-progress -O "$2" "$1"; fi
  else
    die "需要 curl 或 wget。"
  fi
}

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

if [ -z "$FILE" ]; then
  if [ -n "$VER" ]; then api="https://api.github.com/repos/$REPO/releases/tags/v$VER"
  else api="https://api.github.com/repos/$REPO/releases/latest"; fi
  url=$(fetch "$api" - | grep -o '"browser_download_url": *"[^"]*linux-x64\.tar\.gz"' | head -n1 \
        | sed 's/.*"\(https:[^"]*\)"$/\1/') || true
  [ -n "${url:-}" ] || die "没有在 Release 中找到 Linux 安装包（$api）。"
  [ -n "$VER" ] || VER=$(printf '%s' "$url" | sed -n 's/.*RiserFatigue_v\([0-9.]*\)_linux-x64\.tar\.gz$/\1/p')
  say "版本 $VER：$url"
  if [ "$DRY" = 1 ]; then say "（--dry-run：只检查，不下载）"; exit 0; fi
  FILE="$TMP/riserfatigue.tar.gz"
  fetch "$url" "$FILE"
else
  [ -f "$FILE" ] || die "找不到文件 $FILE"
  [ -n "$VER" ] || VER=$(basename "$FILE" | sed -n 's/.*_v\([0-9.]*\)_linux-x64\.tar\.gz$/\1/p')
  [ -n "$VER" ] || VER="local"
  [ "$DRY" = 0 ] || { say "（--dry-run）将安装 $FILE 为版本 $VER"; exit 0; }
fi

DEST="$ROOT/$VER"
say "解压到 $DEST …"
mkdir -p "$TMP/x"
tar -xzf "$FILE" -C "$TMP/x"
[ -x "$TMP/x/$NAME/$NAME" ] || die "安装包中没有程序 $NAME/$NAME。"

# 升级：把当前版本中的用户数据复制到新版本（不覆盖新版本自带的文件）
OLD=""
if [ -L "$ROOT/current" ]; then OLD=$(readlink "$ROOT/current"); fi
if [ -n "$OLD" ] && [ -d "$OLD/$NAME" ] && [ "$OLD" != "$DEST" ]; then
  say "保留旧版本的数据：$OLD"
  for d in solution report figure data/loads data/models _internal/设置; do
    if [ -d "$OLD/$NAME/$d" ]; then
      mkdir -p "$TMP/x/$NAME/$d"
      cp -Rn "$OLD/$NAME/$d/." "$TMP/x/$NAME/$d/" 2>/dev/null || cp -R "$OLD/$NAME/$d/." "$TMP/x/$NAME/$d/"
    fi
  done
  # 用户存入的材料和 S-N 曲线
  if [ -f "$OLD/$NAME/_internal/材料与曲线库.json" ]; then
    cp -f "$OLD/$NAME/_internal/材料与曲线库.json" "$TMP/x/$NAME/_internal/"
  fi
fi
if [ -e "$DEST" ]; then
  [ "$DEST" != "$OLD" ] || die "$DEST 是正在使用的版本；要重装请先运行 sh install.sh --uninstall --purge。"
  rm -rf "$DEST"
fi
mkdir -p "$ROOT"
mv "$TMP/x" "$DEST"
ln -sfn "$DEST" "$ROOT/current"

APP="$ROOT/current/$NAME/$NAME"
mkdir -p "$(dirname "$BIN")"
cat > "$BIN" <<EOF
#!/bin/sh
exec "$APP" "\$@"
EOF
chmod +x "$BIN"

ICON=$(find "$DEST/$NAME" -name icon.png -path '*assets*' 2>/dev/null | head -n1 || true)
mkdir -p "$(dirname "$DESK")"
cat > "$DESK" <<EOF
[Desktop Entry]
Type=Application
Name=RiserFatigue
Name[zh_CN]=深海立管环焊缝缺口应力疲劳分析软件
Comment=Riser girth-weld notch-stress fatigue analysis
Exec="$APP" %f
Icon=${ICON:-utilities-terminal}
Terminal=false
Categories=Science;Engineering;
EOF

say ""
say "安装完成：$DEST"
case ":$PATH:" in
  *":$(dirname "$BIN"):"*) say "  打开界面：riserfatigue" ;;
  *) say "  打开界面：$BIN（$(dirname "$BIN") 不在 PATH 中，可加到 ~/.profile）" ;;
esac
say "  不开界面计算：riserfatigue run --model 模型.npz --load 载荷.csv --env sea --out 结果文件夹"
say "  卸载：sh install.sh --uninstall"

# 界面需要的 Qt 运行库（命令行计算不需要）
miss=""
if command -v ldconfig >/dev/null 2>&1; then
  for l in libxcb-cursor.so.0 libEGL.so.1 libGL.so.1 libxkbcommon-x11.so.0; do
    ldconfig -p 2>/dev/null | grep -q "$l" || miss="$miss $l"
  done
fi
if [ -n "$miss" ]; then
  say ""
  say "界面还缺少运行库：$miss"
  say "  Ubuntu / Debian：sudo apt install libxcb-cursor0 libegl1 libgl1 libxkbcommon-x11-0"
  say "  Fedora：sudo dnf install xcb-util-cursor mesa-libEGL mesa-libGL libxkbcommon-x11"
fi

#!/bin/sh
# Package the filo Wayland host bundle as an AppImage.
#
# The bundle is the relocatable layout produced by
# "dart wayland/tool/wayland.dart build-release":
#
#   <appName>  lib/  data/
#
# Renaming <appName> to AppRun keeps lib/ and data/ next to the executable,
# which is how the host locates the engine, ICU data and assets.
set -eu

usage() {
    cat <<'EOF'
Usage: wayland/create-appimage.sh [options] [appimagetool args...]

Packages build/wayland/<arch>/<mode>/bundle into an AppImage.

Options:
  --release          Package the release bundle (default).
  --debug            Package the debug bundle.
  --arch <arch>      Bundle architecture: x64, arm64 or riscv64
                     (default: the host architecture).
  -h, --help         Show this help.

Any other argument is forwarded to appimagetool.

The bundle must already exist. Build it with:

    dart wayland/tool/wayland.dart build-release
EOF
}

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

script_dir=$(
    unset CDPATH
    cd -- "$(dirname -- "$0")" && pwd
)
root=$(dirname "$script_dir")

build_type=release
arch=""

while [ $# -gt 0 ]; do
    case "$1" in
        --release)
            build_type=release
            shift
            ;;
        --debug)
            build_type=debug
            shift
            ;;
        --profile)
            die "--profile is not supported by the wayland host; use --release or --debug"
            ;;
        --arch)
            [ $# -ge 2 ] || die "--arch expects a value"
            arch=$2
            shift 2
            ;;
        --arch=*)
            arch=${1#*=}
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            # Preserve the remaining arguments for appimagetool.
            break
            ;;
    esac
done

if [ -z "$arch" ]; then
    case "$(uname -m)" in
        x86_64|amd64) arch=x64 ;;
        aarch64|arm64) arch=arm64 ;;
        riscv64) arch=riscv64 ;;
        *) die "unsupported host architecture $(uname -m); pass --arch" ;;
    esac
fi

case "$arch" in
    x64) appimage_arch=x86_64 ;;
    arm64) appimage_arch=aarch64 ;;
    riscv64) appimage_arch=riscv64 ;;
    *) die "unsupported architecture $arch; use x64, arm64 or riscv64" ;;
esac

bundle="$root/build/wayland/$arch/$build_type/bundle"
if [ ! -d "$bundle" ]; then
    printf 'error: no %s bundle at %s\n' "$build_type" "$bundle" >&2
    if [ "$build_type" = release ]; then
        printf 'build it with: dart wayland/tool/wayland.dart build-release\n' >&2
    else
        printf 'debug bundles are staged by the tooling (run, flutter run -d filo_wayland)\n' >&2
    fi
    exit 1
fi

app_name=$(sed -n 's/^name:[[:space:]]*\([A-Za-z0-9_-]*\).*/\1/p' "$root/pubspec.yaml" | head -n 1)
[ -n "$app_name" ] || die "could not read name: from $root/pubspec.yaml"

host="$bundle/$app_name"
[ -x "$host" ] || die "expected host executable at $host"

desktop="$script_dir/waywing.desktop"
[ -f "$desktop" ] || die "missing $desktop"
icon_name=$(sed -n 's/^Icon=//p' "$desktop" | head -n 1)
[ -n "$icon_name" ] || die "no Icon= entry in $desktop"
icon="$script_dir/$icon_name.svg"
[ -f "$icon" ] || die "missing icon $icon"
if [ ! -s "$icon" ]; then
    printf 'warning: %s is empty; the AppImage will have a blank icon\n' "$icon" >&2
fi

# The engine dlopen()s native assets, so its own RUNPATH must contain $ORIGIN.
# shellcheck disable=SC2016 # $ORIGIN is a literal dynamic-linker token.
if command -v readelf >/dev/null 2>&1; then
    if ! readelf -d "$bundle/lib/libflutter_engine.so" 2>/dev/null | grep -qF '$ORIGIN'; then
        printf 'warning: %s has no \$ORIGIN RUNPATH; native assets will not load\n' \
            "$bundle/lib/libflutter_engine.so" >&2
    fi
fi

extract_run=""
if command -v appimagetool >/dev/null 2>&1; then
    appimagetool=$(command -v appimagetool)
else
    cache="$root/.local"
    tool="$cache/appimagetool-$appimage_arch.AppImage"
    if [ ! -s "$tool" ]; then
        mkdir -p "$cache"
        url="https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-$appimage_arch.AppImage"
        printf 'downloading %s\n' "$url" >&2
        if command -v curl >/dev/null 2>&1; then
            curl -fL "$url" -o "$tool"
        elif command -v wget >/dev/null 2>&1; then
            wget -O "$tool" "$url"
        else
            die "appimagetool is not installed and neither curl nor wget is available"
        fi
    fi
    chmod +x "$tool"
    appimagetool=$tool
    # Works without FUSE, which is common in containers and minimal systems.
    extract_run=1
fi

appdir="$root/AppDir"
rm -rf "$appdir"
# -L dereferences the debug bundle's engine/assets symlinks into real files.
cp -RL "$bundle" "$appdir"
mv "$appdir/$app_name" "$appdir/AppRun"
chmod +x "$appdir/AppRun"
cp "$desktop" "$appdir/"
cp "$icon" "$appdir/$icon_name.svg"
# Normalize modes: a restrictive umask must not leak into the image.
chmod -R a+rX "$appdir"
chmod 755 "$appdir/AppRun"

printf 'packaging %s with %s\n' "$bundle" "$appimagetool" >&2

cd "$root"
if [ -n "$extract_run" ]; then
    APPIMAGE_EXTRACT_AND_RUN=1 ARCH="$appimage_arch" "$appimagetool" "$appdir" "$@"
else
    ARCH="$appimage_arch" "$appimagetool" "$appdir" "$@"
fi

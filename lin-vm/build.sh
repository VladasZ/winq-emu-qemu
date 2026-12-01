#!/bin/sh
# Runs in the MSYS2 UCRT64 shell, with the packages the README lists.
set -eu
cd "$(dirname "$0")/.."
dist="$PWD/dist"

# The virglrenderer of the fork, built by its own lin-vm/build.sh into a prefix
# of its own. VIRGL names that prefix when the 2 clones are not side by side.
virgl="${VIRGL:-$PWD/../winq-emu-virglrenderer/dist}"
export PKG_CONFIG_PATH="$virgl/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"

mkdir -p build
cd build
if [ ! -f build.ninja ]; then
    # The flags of build.sh in the root, with a prefix of its own in place of
    # /ucrt64, so the install is 1 folder that can be moved.
    ../configure --target-list=x86_64-softmmu --prefix="$dist" --enable-whpx \
        --enable-opengl --enable-virglrenderer --enable-slirp --disable-docs \
        --disable-plugins
fi
ninja install

# QEMU is started outside of the MSYS2 shell, where no DLL of MSYS2 is on the
# path. So each one it loads goes next to it.
cp "$virgl/bin/libvirglrenderer-1.dll" "$dist/"
# The SDL2.dll of MSYS2 is a thin layer over SDL3. It loads SDL3.dll by itself
# at its start, so ldd does not name it. Without it QEMU opens an error box
# and waits there, also for --version.
cp /ucrt64/bin/SDL3.dll "$dist/"
ldd "$dist/qemu-system-x86_64.exe" "$dist/qemu-img.exe" "$dist/SDL3.dll" |
    awk '$3 ~ /^\/ucrt64\// {print $3}' | sort -u | xargs -r cp -t "$dist"

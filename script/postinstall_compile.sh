#!/bin/bash

#  Copyright 2024 Cix Technology Group Co., Ltd.
#  All Rights Reserved.
#
#  The following programs are the sole property of Cix Technology Group Co., Ltd.,
#  and contain its proprietary and confidential information.
#

# Description: instal and config the original debian root system
# Author: Xinjun
# Date: 2023-10-07
# Revision: original v1.0
#

chown root:root / -R

echo "deb-src http://mirrors.ustc.edu.cn/debian bookworm main" >> /etc/apt/sources.list
apt update
apt-get install -y meson pkg-config cmake x11proto-dev xtrans-dev libxshmfence-dev libpixman-1-dev  libbsd-dev x11-xkb-utils libxkbfile-dev libxfont-dev libxcvt-dev libudev-dev mesa-common-dev libepoxy-dev gcc fontconfig xfonts-utils libgbm-dev libx11-dev libxext-dev libxcb-shm0-dev libx11-xcb-dev libx11-xcb1 libxcb-dri2-0-dev libxcb-dri3-dev libxcb-present-dev libxshmfence-dev libxxf86vm-dev x11-xserver-utils libxrandr-dev libzstd-dev libdrm-dev libwayland-client0 libwayland-dev libwayland-egl-backend-dev libxfixes-dev libxcb-glx0-dev libz-dev wayland-protocols g++ python3-mako llvm llvm-dev libelf-dev byacc flex bison libvulkan-dev  libglm-dev libassimp-dev libxcb-icccm4-dev devscripts ccache

apt build-dep -y chromium
apt build-dep -y mutter

# clean apt install packages
apt-get clean
rm -f /postinstall.sh

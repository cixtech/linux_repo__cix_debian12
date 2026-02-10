#!/bin/bash

#  Copyright 2024 Cix Technology Group Co., Ltd.
#  All Rights Reserved.
#
#  The following programs are the sole property of Cix Technology Group Co., Ltd.,
#  and contain its proprietary and confidential information.
#

# Description: instal and config the original debian root system
# Author: Xinjun
# Date: 2023-10-05
# Revision: original v1.0
#

chown root:root / -R

apt update
apt-get install -y vim #ssh libwayland-server0 libwayland-client0 libwayland-dev #openssh-server
apt install -y libvulkan-dev libwayland-dev libdrm-dev libjpeg-dev libpng-dev psmisc i2c-tools  v4l-utils mtd-utils usbutils pciutils memtool libasound2 alsa-utils
apt install -y dhcpcd

# clean apt install packages
apt-get clean
rm -f /postinstall.sh

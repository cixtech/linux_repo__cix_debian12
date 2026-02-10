#!/bin/bash

#  Copyright 2024 Cix Technology Group Co., Ltd.
#  All Rights Reserved.
#
#  The following programs are the sole property of Cix Technology Group Co., Ltd.,
#  and contain its proprietary and confidential information.
#

# Description: instal and config the original debian root system
# Author: Xinjun
# Date: 2023-10-06
# Revision: original v1.0
#

chown root:root / -R

echo "deb http://mirrors.ustc.edu.cn/debian bookworm main contrib non-free" > /etc/apt/sources.list
apt update

apt install -y task-gnome-desktop xfce4 lightdm iperf3 xfwm4 gdm3 gnome-common

apt-get clean
rm -f /postinstall.sh

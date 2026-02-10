#!/bin/bash

#  Copyright 2024 Cix Technology Group Co., Ltd.
#  All Rights Reserved.
#
#  The following programs are the sole property of Cix Technology Group Co., Ltd.,
#  and contain its proprietary and confidential information.
#

# Description: install and config the original debian root system
# Author: Xinjun
# Date: 2023-09-12
# Revision: original v1.0
#

dpkg -i /cix-debian12.deb

apt-get clean
rm -f /cix-debian12.deb
rm -f /postinstall.sh

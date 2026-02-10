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

# complete with second stage
if [[ -e "debootstrap/debootstrap" ]]; then
    debootstrap/debootstrap --second-stage
    rm -rf /debootstrap

    # Add hostname
    echo "cix-localhost" > /etc/hostname
    # Remove root passwd
    sed -i -e "s/root:x:0:0/root::0:0/g" /etc/passwd

    exit 0
fi

function insert_if_not_exist() {
    local content=$1
    local file=$2
    if [[ -e "$file" ]]; then
        local result=$(grep "$content" $file)
        if [[ ! -n "$result" ]]; then
            echo -e "$content" >> $file
        fi
    fi
}

function replace_line_if_exist() {
    local src=$1
    local dst=$2
    local file=$3

    if [[ -e "$file" ]]; then
        local line=`sed -n "/$src/=" "${file}"`
        if [[ $line -gt 1 ]]; then
            sed -i "${line}c${dst}" "${file}"
        fi
    fi
}

function insert_line_if_exist() {
    local src=$1
    local key=$2
    local dst=$3
    local file=$4

    if [[ -e "$file" ]]; then
        local lineSrc=`sed -n "/$src/=" "${file}"`
        local lineKey=`sed -n "/$key/=" "${file}"`
        #echo "lineSrc($src):$lineSrc, lineKey($key):$lineKey"
        if [[ $lineKey -gt 1 ]] && [[ "$lineSrc" == "" ]]; then
            sed -i "${lineKey}a${dst}" "${file}"
        fi
    fi
}

if [[ ! -v PATH ]]; then
    export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/share/cix/bin
    echo "export PATH=$PATH" >> /root/.bashrc
    echo "export PATH=$PATH" >> /home/cix/.bashrc
fi
if [[ ! -v LD_LIBRARY_PATH ]]; then
    export LD_LIBRARY_PATH=/usr/share/cix/lib
    echo "export LD_LIBRARY_PATH=$LD_LIBRARY_PATH" >> /root/.bashrc
    echo "export LD_LIBRARY_PATH=$LD_LIBRARY_PATH" >> /home/cix/.bashrc
fi
if [[ ! -v GST_PLUGIN_PATH_1_0 ]]; then
    echo "export GST_PLUGIN_PATH_1_0=/usr/share/cix/lib/gstreamer-1.0" >> /root/.bashrc
    echo "export GST_PLUGIN_PATH_1_0=/usr/share/cix/lib/gstreamer-1.0" >> /home/cix/.bashrc
fi
if [[ ! -v GST_PLUGIN_SCANNER ]]; then
    echo "export GST_PLUGIN_SCANNER=/usr/share/cix/libexec/gstreamer-1.0/gst-plugin-scanner" >> /root/.bashrc
    echo "export GST_PLUGIN_SCANNER=/usr/share/cix/libexec/gstreamer-1.0/gst-plugin-scanner" >> /home/cix/.bashrc
fi

export LC_ALL=C LANGUAGE=C LANG=C
export DEBIAN_FRONTEND=noninteractive DEBCONF_NONINTERACTIVE_SEEN=true

#echo "LC_ALL=$LC_ALL"
#echo "LANGUAGE=$LANGUAGE"
#echo "LANG=$LANG"

rm -rf /etc/dpkg/dpkg.cfg.d/multiarch
dpkg --add-architecture arm64


# install modules with apt
apt-get udpate
apt-get install -y --reinstall ca-certificates

if [[ `locale -a | grep zh_CN.utf8` != "zh_CN.utf8" ]]; then
    apt-get install -y locales
    for i in en_US.UTF-8 es_ES.UTF-8 nb_NO.UTF-8 pl_PL.UTF-8 zh_CN.UTF-8
    do
        sed -i '/^#.*'$i'.*$/s/^# //' /etc/locale.gen
    done
    locale-gen
    #dpkg-reconfigure locales
fi

apt-get install -y net-tools network-manager iputils-ping vim python3 systemd-timesyncd #vim ssh libwayland-server0 libwayland-client0 libwayland-dev #openssh-server


#time zone
if [[ ! -e "/etc/localtime" ]]; then
    ln -sf /usr/share/zoneinfo/Asia/Shanghai /etc/localtime
fi

# Reduce package number installed by apt:
echo "APT::Install-Recommends "0" ; APT::Install-Suggests "0" ; " > /etc/apt/apt.conf.d/80donotinstallsuggested

# Set root password
#echo "root:root" | chpasswd

# Allow root SSH login
#touch /etc/ssh/sshd_config.d/cix.conf
#echo "Port 22" > /etc/ssh/sshd_config.d/cix.conf
#echo "PermitRootLogin yes" >> /etc/ssh/sshd_config.d/cix.conf
#echo "PasswordAuthentication yes" >> /etc/ssh/sshd_config.d/cix.conf
#sed -i -e "s/^PermitRootLogin.*\|^#PermitRootLogin.*/PermitRootLogin yes/g" /etc/ssh/sshd_config

# Create some missing files
touch /etc/resolv.conf
insert_if_not_exist "nameserver 114.114.114.114" /etc/resolv.conf
insert_if_not_exist "nameserver 8.8.8.8" /etc/resolv.conf

if [[ ! -e "/etc/network" ]]; then
    mkdir /etc/network
fi
touch /etc/network/interfaces
insert_if_not_exist "auto lo eth0 eth1" /etc/network/interfaces
insert_if_not_exist "allow-hotplug eth0 eth1" /etc/network/interfaces

# Default to performance governor
echo "GOVERNOR=\"performance\"" > /etc/default/cpufrequtils

# switch DHCP client from duid to clientid
if [[ -e "/etc/dhcpcd.conf" ]]; then
    sed -i -e "s/#clientid/clientid/g" /etc/dhcpcd.conf
    sed -i -e "s/duid/#duid/g" /etc/dhcpcd.conf
fi

if [[ ! -e "/etc/systemd/system/getty@tty1.service.d" ]]; then
    mkdir -p "/etc/systemd/system/getty@tty1.service.d"
fi
touch "/etc/systemd/system/getty@tty1.service.d/override.conf"
echo "[Service]" > "/etc/systemd/system/getty@tty1.service.d/override.conf"
echo "ExecStart=" >> "/etc/systemd/system/getty@tty1.service.d/override.conf"
echo "ExecStart=-/sbin/agetty --autologin root --noclear %I 38400 linux" >> "/etc/systemd/system/getty@tty1.service.d/override.conf"

# clean apt install packages
apt-get clean
rm -f /postinstall.sh

# Cleanup
#service dbus stop
#systemctl restart ssh.service

systemctl enable NetworkManager

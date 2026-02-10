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
echo "deb http://mirrors.ustc.edu.cn/debian bookworm main contrib non-free" > /etc/apt/sources.list
apt update

apt-get install -y aptitude fonts-wqy-zenhei xfonts-intl-chinese xfonts-wqy #wqy* #scim scim-pinyin
apt-get install -y x11-utils xinit nfs-common netwox apt-utils libwayland-server0 libwayland-client0 libwayland-dev xserver-xorg-input-mouse xserver-xorg xserver-xorg-input-all xterm

apt install -y task-gnome-desktop sudo openssh-server alsa-utils
apt install -y gstreamer1.0-alsa

apt install -y pkg-config  x11-xkb-utils xinit xserver-xorg cifs-utils dbus-x11

apt-get install -y kmscube libvulkan-dev

apt-get install -y iperf3 bonnie++

# Sky1 bringup packages
apt install -y v4l-utils dhcpcd ethtool iw iproute2 vsftpd pciutils usbutils

dpkg -i /cix-gnome-core-1.43_arm64.deb
dpkg -i /systemd_252.26-1~deb12u2_arm64.deb
apt install -y pulseaudio
apt remove wireplumber
apt remove pipewire-pulse
apt install -y libdrm-etnaviv1 libdrm-freedreno1 libdrm-tegra0 libfdk-aac2 libva-glx2 libva-wayland2
apt install -y bc cpufrequtils wget curl udhcpc

#apt-get install locales net-tools network-manager nfs-common apt nano iputils-ping openssh-server dialog netbase systemd systemd-timesyncd kmod dhcpcd5 dnsutils xorg xfce4-terminal openbox libgl1-mesa-dri python-dev vim valgrind build-essential systemd-sysv gdb libvulkan1 libvulkan-dev libdrm2 libdrm-dev cpufrequtils libwayland-server0 libwayland-client0 libwayland-dev libffi7 libffi-dev weston cgdb gdbserver ethtool tcpdump iproute2 bc rsyslog rsync logrotate strace libelf-dev binutils-dev libdw-dev libslang2-dev libiberty-dev libunwind8-dev libperl-dev libbabeltrace-dev systemtap-sdt-dev libbz2-dev libssl-dev flex bison openssl cpuset wayland-protocols cmake pkg-config git ca-certificates python3-distutils libc6 libstdc++6 file
#apt-get install net-tools network-manager iputils-ping vim xinit nfs-common netwox gnome apt-utils xserver-xorg-input-mouse xserver-xorg xserver-xorg-input-all gdm3 chromium libreoffice

#result=$(grep "/usr/bin/weston" /root/.bashrc)
#if [[ ! -n "$result" ]]; then
#    echo -e "weston=\$(ps -a | grep \"weston\")\nif [[ ! -n \"\$weston\" ]]; then\n    XDG_RUNTIME_DIR=/run /usr/bin/weston --tty=1 --backend=drm-backend.so --idle-time=0 --xwayland &\nfi" >> /root/.bashrc
#fi

#if [[ -e "/etc/init.d/startx.sh" ]]; then
#    ln -s /etc/init.d/startx.sh /etc/rc0.d/K10x
#    ln -s /etc/init.d/startx.sh /etc/rc3.d/S10x
#fi

#if [[ `locale -a | grep zh_CN.utf8` == "zh_CN.utf8" ]]; then
#    lang=`cat /root/.bashrc | grep "export LANG="`
#    if [[ $lang != *"LANG="* ]]; then
#        echo "export LANG=zh_CN.utf8" >> /root/.bashrc
#    fi
#fi

# set default display manager
#if [[ -e "/usr/sbin/gdm3" ]]; then
#    echo "/usr/sbin/gdm3" > "/etc/X11/default-display-manager"
#fi

#auto login
##for lightdm
#if [[ -e "/usr/share/lightdm/lightdm.conf.d/01_debian.conf" ]]; then
#   if [[ `cat /usr/share/lightdm/lightdm.conf.d/01_debian.conf | grep "autologin-user"` != "autologin-user"* ]]; then
#       echo "autologin-user=root" >> /usr/share/lightdm/lightdm.conf.d/01_debian.conf
#   fi
#fi
#replace_line_if_exist "autologin-user=" "autologin-user=root" "/etc/lightdm/lightdm.conf"
#replace_line_if_exist "autologin-user-timeout=" "autologin-user-timeout=0" "/etc/lightdm/lightdm.conf"
#replace_line_if_exist "auth      required pam_succeed_if.so" "# auth      required pam_succeed_if.so user != root quiet_success" "/etc/pam.d/lightdm-autologin"
#insert_if_not_exist "autologin-user=root" "/usr/share/lightdm/lightdm.conf.d/01_debian.conf"
#for gdm3
#if [[ -e "/etc/gdm3/daemon.conf" ]]; then
#    replace_line_if_exist "AutomaticLoginEnable =" "AutomaticLoginEnable = true" "/etc/gdm3/daemon.conf"
#    replace_line_if_exist "AutomaticLogin =" "AutomaticLogin = root" "/etc/gdm3/daemon.conf"
#    insert_line_if_exist "AllowRoot =" "security" "AllowRoot = true" "/etc/gdm3/daemon.conf"
#fi
#if [[ -e "/etc/pam.d/gdm-autologin" ]]; then
#    replace_line_if_exist "auth	required	pam_succeed_if.so" "# auth	required	pam_succeed_if.so user != root quiet_success" "/etc/pam.d/gdm-autologin"
#fi
#if [[ -e "/etc/pam.d/gdm-password" ]]; then
#    replace_line_if_exist "auth	required	pam_succeed_if.so" "# auth	required	pam_succeed_if.so user != root quiet_success" "/etc/pam.d/gdm-password"
#fi

useradd -m -G sudo cix
echo "cix:cix" | chpasswd
if [[ -e "/etc/gdm3/daemon.conf" ]]; then
    replace_line_if_exist "AutomaticLoginEnable =" "AutomaticLoginEnable = true" "/etc/gdm3/daemon.conf"
    replace_line_if_exist "AutomaticLogin =" "AutomaticLogin = cix" "/etc/gdm3/daemon.conf"
fi


#disable system sleep
#if [[ -e "/etc/systemd/logind.conf" ]]; then
#    replace_line_if_exist "HandleLidSwitch=" "HandleLidSwitch=ignore" "/etc/systemd/logind.conf"
#fi

# clean apt install packages
apt-get clean
rm -f /postinstall.sh

#systemctl restart ssh.service
# XDG_RUNTIME_DIR=/run /usr/bin/weston --tty=1 --backend=drm-backend.so --idle-time=0 --xwayland &
#systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target
systemctl enable getty@tty1.service
#service lightdm start
#service lightdm start
#service lightdm stop
#service gdm3 start

#dpkg-reconfigure gdm3

#dpkg-reconfigure locales

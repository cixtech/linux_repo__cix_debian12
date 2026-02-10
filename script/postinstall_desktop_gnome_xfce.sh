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
apt -y upgrade

apt-get install -y aptitude fonts-wqy-zenhei xfonts-intl-chinese xfonts-wqy x11-utils xinit nfs-common netwox \
  apt-utils libwayland-server0 libwayland-client0 libwayland-dev xserver-xorg-input-mouse xserver-xorg-input-all \
  xterm sudo openssh-server alsa-utils gstreamer1.0-alsa pkg-config x11-xkb-utils xinit xserver-xorg cifs-utils \
  dbus-x11 kmscube libvulkan-dev bonnie++ dkms gstreamer1.0-libav pulseaudio pulseaudio-module-bluetooth \
  libdrm-etnaviv1 libdrm-freedreno1 libdrm-tegra0 libfdk-aac2 libva-glx2 libva-wayland2 bc cpufrequtils wget \
  curl udhcpc cracklib-runtime ntfs-3g initramfs-tools zstd libportal-gtk3-1 python3-xdg gir1.2-totemplparser-1.0 \
  policykit-1 xdg-utils libxnvctrl0 libunwind-16 libc++abi1-16 libc++1-16 libxnvctrl0 libunwind-16 libopenh264-7 \
  libc++abi1-16 libc++1-16 bonnie++ hwloc-nox ibverbs-providers libatlas3-base libhwloc15 libibverbs1 libmpich12 \
  debian-keyring fprintd libpam-fprintd glmark2-drm glmark2-es2-drm glmark2-es2-wayland glmark2-es2-x11 \
  glmark2-wayland glmark2-x11 iperf3 lm-sensors libdrm-etnaviv1 libdrm-freedreno1 libdrm-tegra0 libgdbm6 \
  libhwloc15 libsensors5 libva-glx2 libwayland-bin memtester perl libslurm38 mpich gstreamer1.0-tools \
  gstreamer1.0-plugins-bad python3-pip v4l-utils dhcpcd ethtool iw iproute2 vsftpd pciutils usbutils \
  smplayer fcitx5  fcitx5-chinese-addons fcitx5-config-qt fcitx5-frontend* iptables \
  ffmpeg power-profiles-daemon perl memtester \
  libc++1-16 libc++abi1-16 libdouble-conversion3 libevent-2.1-7 \
  libharfbuzz-subset0 libminizip1 libopenh264-7 libunwind-16 libxnvctrl0 xdg-utils \
  bonnie++ alsa-ucm-conf mpich libfdk-aac2 fprintd glmark2-x11 glmark2-wayland glmark2-es2-x11 \
  glmark2-es2-wayland glmark2-es2-drm glmark2-drm iperf3 lm-sensors libdrm-etnaviv1 \
  libdrm-freedreno1 libdrm-tegra0 libva-glx2 libwayland-bin qtwayland5 qt6-wayland rfkill


apt remove -y wireplumber pipewire-pulse

apt download gnome-core
dpkg-deb -R gnome-core_*.deb gnome-core
sed -i s/"pipewire-audio,"/""/g gnome-core/DEBIAN/control
sed -i s/"Version: 1:43+1"/"Version: 1:43+1+cix"/g gnome-core/DEBIAN/control
dpkg-deb -b gnome-core gnome-core_arm64.deb
dpkg -i ./gnome-core_arm64.deb
rm -rf gnome-core*


# pip install for cix-npu-onnxruntim
pip3 install numpy==1.26.4 -i https://pypi.tuna.tsinghua.edu.cn/simple --break-system-packages
pip3 install sympy onnx protobuf flatbuffers humanfriendly coloredlogs packaging -i https://pypi.tuna.tsinghua.edu.cn/simple --break-system-packages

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
if [[ -e "/usr/share/lightdm/lightdm.conf.d/01_debian.conf" ]]; then
   if [[ `cat /usr/share/lightdm/lightdm.conf.d/01_debian.conf | grep "autologin-user"` != "autologin-user"* ]]; then
       echo "autologin-user=root" >> /usr/share/lightdm/lightdm.conf.d/01_debian.conf
   fi
fi
replace_line_if_exist "autologin-user=" "autologin-user=root" "/etc/lightdm/lightdm.conf"
replace_line_if_exist "autologin-user-timeout=" "autologin-user-timeout=0" "/etc/lightdm/lightdm.conf"
replace_line_if_exist "auth      required pam_succeed_if.so" "# auth      required pam_succeed_if.so user != root quiet_success" "/etc/pam.d/lightdm-autologin"
insert_if_not_exist "autologin-user=root" "/usr/share/lightdm/lightdm.conf.d/01_debian.conf"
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

if [[ -e "/home/${SUDO_USER}" ]]; then
    rm -rf "/home/${SUDO_USER}"
fi
useradd -m -G sudo cix
echo "cix:cix" | chpasswd
if [[ -e "/etc/gdm3/daemon.conf" ]]; then
    replace_line_if_exist "AutomaticLoginEnable =" "AutomaticLoginEnable = true" "/etc/gdm3/daemon.conf"
    replace_line_if_exist "AutomaticLogin =" "AutomaticLogin = cix" "/etc/gdm3/daemon.conf"
fi

sed -i '2i\127.0.1.1 cix-localhost' /etc/hosts


usermod -a -G users,cdrom,floppy,audio,dip,video,plugdev,netdev,bluetooth cix -s /bin/bash
chgrp shadow /etc/shadow  /etc/gshadow   /sbin/unix_chkpwd
chmod g+s  /sbin/unix_chkpwd
chmod u+s  /usr/bin/passwd


#disable system sleep
#if [[ -e "/etc/systemd/logind.conf" ]]; then
#    replace_line_if_exist "HandleLidSwitch=" "HandleLidSwitch=ignore" "/etc/systemd/logind.conf"
#fi

# clean apt install packages
apt-get clean
apt-get -y autoremove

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

# grow root
growRoot="#!/bin/sh

# Grow root. This will expand the root partition to the total disk
grow_root() {
    echo "auto grow the root size"
	local uuid=\$(echo \$(cat /proc/cmdline) | awk -F \"root=\" '{print \$2}' | awk -F \"=\" '{print \$2}' | awk '{print \$1}')
	case \$uuid in
	*-*-*-*-*)
		local root=\$(blkid | grep \"\$uuid\" | awk -F \":\" '{print \$1}')
		local device=\$root
		case \$device in
		*[0-9])
			device=\${device:0:\${#device}-1}
			case \$device in
			*p)
				device=\${device:0:\${#device}-1}
				;;
			esac
			;;
		esac
		echo \"root uuid: \${uuid}, device: \${device}, root: \${root}\"

		if [ ! -e /tmp/rootfs ]; then
			mkdir -p /tmp/rootfs
		fi
		mount \$root /tmp/rootfs
		local dfSize=\$((\$(df | grep \$root | awk '{print \$2}') * 1024 / 1000 / 1000 / 1000))
		umount /tmp/rootfs
		local fdiskSize=\$(fdisk -l | grep root | awk -F \"G\" '{print \$1}' | awk '{print \$4}')
		local totalSize=\$(fdisk -l | grep \"Disk \${device}\" | awk -F \": \" '{print \$2}' | awk '{print \$1}')
		dfSize=\$(echo \$dfSize | awk -F \".\" '{print \$1}')
		fdiskSize=\$(echo \$fdiskSize | awk -F \".\" '{print \$1}')
		totalSize=\$((\${totalSize} * 512 / 1000 / 1000 / 1000))
		echo \"dfSize=\${dfSize}, fdiskSize=\${fdiskSize} totalSize=\${totalSize}\"
		if [ \$dfSize -lt \$((\$fdiskSize - 50)) ]; then
			e2fsck -f -y \$root
			resize2fs \$root \${fdiskSize}G
			echo \"resize \$root to \${fdiskSize}G only\"
			return
		fi
		if [ \$dfSize -lt \$((\$totalSize - 50)) ]; then
			/bin/cix-gpt -f \$device --expand-root auto
			echo \"expand root partition\"
		else
			echo \"no work to expand root\"
		fi
		;;
	*)
		echo \"invalid uuid: \${uuid}\"
		return
		;;
	esac
}

# grow_root > /run/initramfs/growroot.log
"
echo "${growRoot}" > "/etc/initramfs-tools/scripts/init-top/growroot.sh"
chmod a+x "/etc/initramfs-tools/scripts/init-top/growroot.sh"

echo "#!/bin/sh" > "/usr/share/initramfs-tools/hooks/growroot"
echo ". /usr/share/initramfs-tools/scripts/functions" >> "/usr/share/initramfs-tools/hooks/growroot"
echo ". /usr/share/initramfs-tools/hook-functions" >> "/usr/share/initramfs-tools/hooks/growroot"
echo "copy_exec /sbin/resize2fs" >> "/usr/share/initramfs-tools/hooks/growroot"
echo "copy_exec /bin/cix-gpt" >> "/usr/share/initramfs-tools/hooks/growroot"
chmod a+x "/usr/share/initramfs-tools/hooks/growroot"

#!/bin/bash

DISK="/dev/nvme0n1"
PARTITION_NO="8"
PARTITION_DEV="${DISK}p${PARTITION_NO}"

# check mount status
if mount | grep "$PARTITION_DEV"; then
    echo "${PARTITION_DEV} has been mounted"
    exit 0
fi

# Set root password
echo "root:root" | chpasswd

# Allow root SSH login
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
sed -i -e "s/^PermitRootLogin.*\|^#PermitRootLogin.*/PermitRootLogin yes/g" /etc/ssh/sshd_config
systemctl restart ssh

# create data partition by fdisk
fdisk "${DISK}" <<EOF
n
${PARTITION_NO}


w
EOF
if [ $? -ne 0 ]; then
    echo "fdisk fail"
    exit 1
fi

# wait for ready
while ! ls "${PARTITION_DEV}" >/dev/null 2>&1; do
    sleep 1
done

# format ext4
echo "format ${PARTITION_DEV} partition to ext4"
yes | mkfs.ext4 "${PARTITION_DEV}"

# manual mount data partition by fstab
mkdir -p /root/data
echo "mount ${PARTITION_DEV} /root/data"
mount "${PARTITION_DEV}" /root/data

# set auto mount by fstab data partition
echo "auto mount data partition by fstab"
echo "${PARTITION_DEV} /root/data ext4 defaults 0 2" | tee -a /etc/fstab

# modify docker data root path
echo "modify docker data root path"
mkdir -p /etc/docker
touch /etc/docker/daemon.json
cat <<EOF | tee /etc/docker/daemon.json
{
    "data-root": "/root/data/docker"
}
EOF

sleep 1
systemctl restart docker
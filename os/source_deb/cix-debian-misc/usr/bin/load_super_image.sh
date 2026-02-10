#!/bin/bash
SUPER_IMG=$1
DOCKER_IMAGE=cix_android
rm -rf super_img
mkdir super_img
tar -xvf $SUPER_IMG
# mount system as root
mkdir super_img/root
mount super_img/system_a.img super_img/root -o rw
mount super_img/system_ext_a.img super_img/root/system_ext -o rw
mount super_img/product_a.img super_img/root/product -o rw
mount super_img/vendor_a.img super_img/root/vendor -o rw
rm super_img/root/vendor/etc/fstab.cix

VERSION=$(cat super_img/root/vendor/build.prop | grep ro.vendor.build.version.release |awk -F= '{print $2}')
docker rmi -f $DOCKER_IMAGE:$VERSION
tar --xattrs -c -C super_img/root . | docker import -c 'ENTRYPOINT ["/init", "androidboot.hardware=cix"]' - $DOCKER_IMAGE:$VERSION

umount super_img/root/system_ext
umount super_img/root/product
umount super_img/root/vendor
umount super_img/root
rm -rf super_img

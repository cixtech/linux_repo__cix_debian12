#!/bin/bash

case "$1" in 
    start)
        mkdir -p /dev/pts
        mount -t devpts none /dev/pts

        mount -t configfs none /sys/kernel/config
        cd /sys/kernel/config/usb_gadget

        mkdir -p g_adb
        cd g_adb

        echo "0x18d1" > idVendor
        echo "0x4e26" > idProduct

        mkdir -p configs/c.1
        mkdir -p functions/ffs.adb

        mkdir -p strings/0x409
        mkdir -p configs/c.1/strings/0x409

        SN=$(dmidecode -t 1 | grep Serial | sed -E 's/^[^:]+:[[:space:]]*//')
        if [[ $SN == System* ]]; then
            SN=$(dmidecode -t 4 | grep Serial | sed -E 's/^[^:]+:[[:space:]]*//')
        fi
        echo $SN > strings/0x409/serialnumber
        echo "Google Inc." > strings/0x409/manufacturer
        echo "FunctionFS gadget (adb)" > strings/0x409/product

        echo "Conf 1" > configs/c.1/strings/0x409/configuration
        echo 120 > configs/c.1/MaxPower

        ln -s functions/ffs.adb configs/c.1

        mkdir -p /dev/usb-ffs/adb
        mount -o uid=2000,gid=2000 -t functionfs adb /dev/usb-ffs/adb

        /usr/bin/adbd &

        sleep 1

        UDC=9010000.usb-controller
        echo $UDC > /sys/kernel/config/usb_gadget/g_adb/UDC

        /usr/bin/cix_adbd_usb_check.sh &
        ;;

    stop)
        echo none > /sys/kernel/config/usb_gadget/g_adb/UDC
        ;;

    restart|reload|force-reload)
        echo "Error: argument '$1' not supported" >&2
        exit 3
        ;;
    *)
        cho "Usage: adbd start|stop" >&2
        exit 3
        ;;
esac



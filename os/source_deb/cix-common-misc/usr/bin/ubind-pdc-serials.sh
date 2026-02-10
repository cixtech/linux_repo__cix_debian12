#!/usr/bin/env bash

#  Copyright 2024 Cix Technology Group Co., Ltd.
#  All Rights Reserved.
#
#  The following programs are the sole property of Cix Technology Group Co., Ltd.,
#  and contain its proprietary and confidential information.
#

# Description: unbind the pdc serials
# Author: Xinjun
# Date: 2023-11-10
# Revision: original v1.0
#

BLUE="\e[94m"
YELLOW="\e[33m"
RED="\e[31m"
NC="\e[0m"

function do_help() {
    echo -e "${BOLD}Usage:"
    echo -e "    $0 ${CYAN} <options>${NORMAL}"
    echo

cat <<EOF
    -h, --help :                       Show the help information.
    -b, --bind :                       Bind and convert the ftdi device to uart(/dev/ttyUSB*).
    -u, --unbind :                     Unbind and convert uart(/dev/ttyUSB*) to ftdi device.

EOF
}

function do_bind() {
    sudo modprobe ftdi_sio vendor=0x403 product=0x6043
    sudo echo -n 0403 6043 | sudo tee /sys/bus/usb-serial/drivers/ftdi_sio/new_id
    echo "uart list:"
    ls -l /dev/ttyUSB*
}

function do_unbind() {
    #sleep 10
    sleep 1

    local devices=`find /sys/bus/usb/drivers/ftdi_sio/ -name "*:*"`

    if [[ "$devices" == "" ]]; then
        echo -e "${RED}No PDC devices${NC}"
        exit 1
    fi

    arr=($devices)
    len=${#arr[@]}

    for ((i=0;i<$len;i++))
    do
        device=${arr[$i]}
        #echo "$device"
        if [[ -e "$device" ]]; then
            name=`basename $device`
            if [[ -e "/sys/bus/usb/devices/$name" ]]; then
                node=`echo $name | awk -F ':' '{print $1}'`
                if [[ -e "/sys/bus/usb/devices/$node/serial" ]]; then
                    if [[ `cat /sys/bus/usb/devices/$node/serial` == "PDC"* ]]; then
                        echo -n "$name" | tee /sys/bus/usb/drivers/ftdi_sio/unbind
                        echo "  ubind ftdi device: $name"
                    fi
                fi
            fi
        fi
    done
    echo "uart list:"
    ls -l /dev/ttyUSB*
}

while [[ $# -gt 0 ]]; do
    case $1 in
    ("-h" | "--help")
        do_help
        exit 0
        ;;
    ("-b" | "--bind")
        do_bind
        exit 0
        ;;
    ("-u" | "--unbind")
        do_unbind
        exit 0
        ;;
    (*)
        echo "$1"
        ;;
    esac
    shift
done

do_unbind

#!/bin/sh

for x in $(cat /proc/cmdline); do
	case $x in
	resume=*)
		echo "resume"
                RESUME="${x#resume=}"
                case $RESUME in
                UUID=*)
                        RESUME="/dev/disk/by-uuid/${RESUME#UUID=}"
			echo "cmdline has uuid"
			echo $RESUME
			;;
                PARTUUID=*)
			RESUME="/dev/disk/by-partuuid/${RESUME#PARTUUID=}"
			echo "cmdline has part uuid"
			echo $RESUME
                esac
                ;;
	esac
done
DEV=$(readlink -f  "$RESUME")
echo $DEV
DEV=/sys/class/block/${DEV##*/}/dev
if [ -r "$DEV" ]; then
        read -r MAJMIN < "$DEV"
fi
if [ -z "$MAJMIN" ]; then
	echo "no majmin"
	swapon $RESUME
	mount -o remount,rw / /
        exit 0
fi
echo $MAJMIN
echo "${MAJMIN}" > /sys/power/resume
swapon $RESUME

#!/bin/bash
video_devices=($(ls /dev/video* 2>/dev/null | sort -V))
linux_version=$(uname -r)
modprobe cfg80211
modprobe uhid

modprobe x_tables
modprobe ip_tables
modprobe libcrc32c
modprobe nf_defrag_ipv4
modprobe nf_defrag_ipv6
modprobe nf_conntrack
modprobe nf_nat
modprobe iptable_nat
modprobe xt_MASQUERADE

if [ -e /dev/dma_heap/reserved ];then
    ln -s /dev/dma_heap/reserved /dev/dma_heap/linux,cma
fi

# create symlink of video decoder for chromium
mvxdec='/usr/share/cix/bin/mvx_decoder'
if [ -x ${mvxdec} ]; then
    vdecdev=$(${mvxdec} -f raw -i h264 -o yuv420_nv12 /dev/null /dev/null | grep /dev/video)
    vdecdev=${vdecdev#*\'}
    vdecdev=${vdecdev%\'*}
    if [ -e "${vdecdev}" ]; then
        ln -s "${vdecdev}" /dev/video-cixdec0
    fi
fi

if [ ! -e /dev/video-cixdec0 ]; then
    new_devices=($(ls /dev/video* 2>/dev/null | sort -V))
    index=0
    while [ $index -lt ${#video_devices[@]} ]; do
        if [ "${video_devices[$index]}" != "${new_devices[$index]}" ]; then
            break
        fi
        ((index++))
    done
    if [ $index -lt ${#new_devices[@]} ]; then
        ln -s "${new_devices[$index]}" /dev/video-cixdec0
    fi
fi

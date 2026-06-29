#!/bin/bash

[[ `cat /proc/device-tree/model | grep -a EVB` ]] && cp /usr/share/alsa/ucm2/conf.d/cix-ipbloq-hda/HiFi_evb.conf /usr/share/alsa/ucm2/conf.d/cix-ipbloq-hda/HiFi.conf
[[ `cat /sys/devices/virtual/dmi/id/board_name |grep -a Radxa` ]] && cp /usr/share/alsa/ucm2/conf.d/cix-ipbloq-hda/HiFi_radxa.conf /usr/share/alsa/ucm2/conf.d/cix-ipbloq-hda/HiFi.conf
[[ `cat /sys/devices/virtual/dmi/id/board_name |grep -a Phecda` ]] && cp /usr/share/alsa/ucm2/conf.d/cix-ipbloq-hda/HiFi_evb.conf /usr/share/alsa/ucm2/conf.d/cix-ipbloq-hda/HiFi.conf
[[ `aplay -l | grep -i HDA` ]] && cp /usr/share/alsa/ucm2/conf.d/cix_sky1/HiFi_hda.conf /usr/share/alsa/ucm2/conf.d/cix_sky1/HiFi.conf
[[ `aplay -l | grep -i HDA` ]] || cp /usr/share/alsa/ucm2/conf.d/cix_sky1/HiFi_i2s.conf /usr/share/alsa/ucm2/conf.d/cix_sky1/HiFi.conf

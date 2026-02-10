#!/bin/bash
for file in /sys/fs/pstore/*; do
    [ -f "$file" ] || continue
    cp "$file" "/var/lib/systemd/pstore/$(basename $file)-$(date +%Y%m%d-%H%M%S)"
done

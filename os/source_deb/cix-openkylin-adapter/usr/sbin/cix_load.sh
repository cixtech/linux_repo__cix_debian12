#!/bin/sh
insmod /lib/modules/$(uname -r)/extra/aipu.ko

insmod /lib/modules/$(uname -r)/kernel/drivers/video/backlight/pwm_bl.ko
insmod /lib/modules/$(uname -r)/kernel/drivers/gpu/drm/cix/cix_edp_panel.ko
insmod /lib/modules/$(uname -r)/kernel/drivers/gpu/drm/display/drm_dp_aux_bus.ko
insmod /lib/modules/$(uname -r)/kernel/drivers/gpu/drm/display/drm_display_helper.ko
insmod /lib/modules/$(uname -r)/kernel/drivers/gpu/drm/cix/dptx/trilin-dpsub.ko
insmod /lib/modules/$(uname -r)/kernel/drivers/gpu/drm/cix/linlon-dp/linlon-dp.ko

insmod /lib/modules/$(uname -r)/extra/memory_group_manager.ko
insmod /lib/modules/$(uname -r)/extra/protected_memory_allocator.ko
insmod /lib/modules/$(uname -r)/extra/mali_kbase.ko
insmod /lib/modules/$(uname -r)/extra/amvx.ko

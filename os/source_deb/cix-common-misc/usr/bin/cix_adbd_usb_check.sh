
#!/bin/sh

# 目标配置路径
UDC_FILE="/sys/kernel/config/usb_gadget/g_adb/UDC"
UDC_DIR="/sys/class/udc/"

# 持续检测 UDC 状态
while true; do
    # 检查当前 UDC 是否已绑定
    current_udc=$(cat $UDC_FILE 2>/dev/null)
    
    if [ -z "$current_udc" ]; then
        # 获取可用 UDC 设备列表中的第一个
        available_udc=9010000.usb-controller
        
        if [ -n "$available_udc" ]; then
            # 绑定首个可用 UDC
            echo $available_udc > $UDC_FILE 2>/dev/null
            if [ $? -eq 0 ]; then
                echo "$(date): UDC $available_udc bound successfully" 
            fi
        else
            echo "$(date): No available UDC devices found"
        fi
    fi
    
    sleep 1
done

#!/bin/bash
CONTAINER_NO=0
DOCKER_IMAGE=cix_android:14
PORT_NO=10000
DISPLAY_ID=0
DOCKER_DNSSTR=""
SERIAL_NUMBER=""
DISPLAY_MODE=0
ANDROID_VERSION=14

run_cmd() {
    cmd=$1
    eval "$cmd"
    if [ $? -ne 0 ]; then
        echo "$(date +"%Y-%m-%d %H:%M:%S") $cmd error."
        exit 1
    fi
    echo "$(date +"%Y-%m-%d %H:%M:%S") $cmd"
}

get_docker_gateway(){
    DOCKER_NETWORK_IP=$(docker network inspect -f '{{range .IPAM.Config}}{{.Gateway}}{{end}}' $CONTAINER_NAME)
    echo $DOCKER_NETWORK_IP
}

get_dns(){
    NDSN=$(cat /etc/resolv.conf | grep nameserver|wc -l)
    DOCKER_DNSSTR+="androidboot.redroid_net_ndns=$NDSN "
    for ((i=1;i<=$NDSN;i++)); do
        DOCKER_DNSSTR+="androidboot.redroid_net_dns$i=$(cat /etc/resolv.conf | grep nameserver|awk -v a=$i 'NR==a {print $2}') "
    done
    echo $DOCKER_DNSSTR
}

docker_run() {
    CONTAINER_ID=$(docker ps -a | grep -w $CONTAINER_NAME | awk '{print $1}')
    if [ "$CONTAINER_ID"x != ""x ]; then
        echo "container name $CONTAINER_NAME is exist: $CONTAINER_ID, I will delete it!"
        docker rm -f $CONTAINER_ID
    fi
    run_cmd "docker run -itd --name=$CONTAINER_NAME --privileged --cpuset-cpus="0-11" \
    -v $DATA_DIR:/data \
    -p $PORT_NO:5555 -p $DOCKER_NETWORK_IP:53:53 -p $DOCKER_NETWORK_IP:53:53/udp \
    --network $CONTAINER_NAME $DOCKER_IMAGE androidboot.hwc.device=$DISPLAY_ID androidboot.serialno=$SERIAL_NUMBER_$CONTAINER_NO \
    androidboot.docker.gateway=$DOCKER_NETWORK_IP androidboot.soc_type=sky1 androidboot.displaymode=$DISPLAY_MODE \
    androidboot.lcd_density=160 $DOCKER_DNSSTR"
}

main() {
    while getopts "c:d:m:v:" opt; do
        case $opt in
            c) CONTAINER_NO=$OPTARG ;;
            d) DISPLAY_ID=$OPTARG ;;
            m) DISPLAY_MODE=$OPTARG ;;
            v) ANDROID_VERSION=$OPTARG ;;
            ?) echo "Usage: $0 [-c container_no] [-d display_id] [-m display_mode] [-v android_verison]"; exit 1 ;;
        esac
    done

    echo "containerId: $CONTAINER_NO, displayId: $DISPLAY_ID, displayMode: $DISPLAY_MODE, androidVerison: $ANDROID_VERSION"
    SERIAL_NUMBER=$(dmidecode -t 4 | grep Serial)
    SERIAL_NUMBER=${SERIAL_NUMBER##*: }
    PORT_NO=`expr $PORT_NO + $CONTAINER_NO`
    CONTAINER_NAME="android"_$CONTAINER_NO
    DOCKER_NETWORK=$(docker network ls | grep -w $CONTAINER_NAME| wc -l)
    DOCKER_IMAGE="cix_android:"$ANDROID_VERSION
    echo "serialNum: $SERIAL_NUMBER, portNo: $PORT_NO, contianerName: $CONTAINER_NAME, dockerNetwork: $DOCKER_NETWORK"
    if [ ${DOCKER_NETWORK} -lt 1 ]; then
        echo "create network for $CONTAINER_NAME"
        run_cmd "docker network create -d bridge $CONTAINER_NAME"
    else
        echo "network for $CONTAINER_NAME is exist"
    fi
    get_docker_gateway

    DATA_DIR="~/data/android_data/data_$CONTAINER_NO"
    if [ ! -d $DATA_DIR ]; then
        run_cmd "mkdir -p $DATA_DIR"
    else
        echo "$DATA_DIR is exist"
    fi

    get_dns

    docker_run
}

main "$@"

#!/bin/bash

# Usage: ./UpdateFirmware.sh <firmware_folder> <ip_list_file>

FIRMWARE_FOLDER="$1"
IP_LIST_FILE="$2"

if [[ ! -d "$FIRMWARE_FOLDER" ]]; then
    echo "Firmware folder not found: $FIRMWARE_FOLDER"
    exit 1
fi

if [[ ! -f "$IP_LIST_FILE" ]]; then
    echo "IP list file not found: $IP_LIST_FILE"
    exit 1
fi

NOT_POWERED_ON=()

# Check power status for all devices first
for IP in $(cat "$IP_LIST_FILE"); do
    echo "Checking power status for device: $IP"
    POWER_STATUS=$(racadm -r "$IP" -u <username> -p <password> serveraction powerstatus 2>/dev/null | grep -i "Power State" | awk -F: '{print $2}' | xargs)
    if [[ "$POWER_STATUS" != "ON" ]]; then
        NOT_POWERED_ON+=("$IP ($POWER_STATUS)")
    fi
done

if [[ ${#NOT_POWERED_ON[@]} -gt 0 ]]; then
    echo "The following devices are not powered on:"
    for DEV in "${NOT_POWERED_ON[@]}"; do
        echo "  $DEV"
    done
    echo "Firmware files to be sent:"
    for FW_FILE in "$FIRMWARE_FOLDER"/*; do
        echo "  $(basename "$FW_FILE")"
    done
    read -p "Some devices are not powered on. Do you want to continue with the firmware update? (y/N): " CONFIRM
    if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
        echo "Aborting firmware update."
        exit 1
    fi
fi

# Proceed with firmware update for powered on devices
for IP in $(cat "$IP_LIST_FILE"); do
    POWER_STATUS=$(racadm -r "$IP" -u <username> -p <password> serveraction powerstatus 2>/dev/null | grep -i "Power State" | awk -F: '{print $2}' | xargs)
    if [[ "$POWER_STATUS" != "ON" ]]; then
        echo "Device $IP is not powered on (status: $POWER_STATUS). Skipping firmware update."
        continue
    fi

    echo "Updating firmware on device: $IP"
    for FW_FILE in "$FIRMWARE_FOLDER"/*; do
        echo "Uploading firmware file: $FW_FILE"
        racadm -r "$IP" -u <username> -p <password> update -f "$FW_FILE"
        if [[ $? -ne 0 ]]; then
            echo "Firmware update FAILED for $IP with file $FW_FILE"
        else
            echo "Firmware update succeeded for $IP with file $FW_FILE"
        fi
    done
done

echo "Firmware update process completed."
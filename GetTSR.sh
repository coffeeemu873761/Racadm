#!/bin/bash

# Usage: ./GetTSR.sh <ip_list.txt> <output_folder>

IP_LIST="$1"
OUTPUT_FOLDER="$2"
TSR_FOLDER="$OUTPUT_FOLDER/TSRs"

if [[ ! -f "$IP_LIST" ]]; then
    echo "IP list file not found: $IP_LIST"
    exit 1
fi

if [[ -d "$TSR_FOLDER" ]]; then
    read -p "TSRs folder already exists. Abort (a) or Append (p)? [a/p]: " choice
    if [[ "$choice" != "p" ]]; then
        echo "Aborting."
        exit 1
    fi
else
    mkdir -p "$TSR_FOLDER"
fi

while read -r IP; do
    if [[ -z "$IP" ]]; then continue; fi

    # Check if device is powered on (ping test)
    ping -c 1 -W 2 "$IP" &>/dev/null
    if [[ $? -ne 0 ]]; then
        echo "Device $IP is not reachable (may be powered off)."
        read -p "Continue to next device? [y/n]: " cont
        if [[ "$cont" != "y" ]]; then
            echo "Aborting."
            exit 1
        fi
        continue
    fi

    # Generate TSR (replace with actual racadm command)
    echo "Generating TSR for $IP..."
    racadm -r "$IP" -u <username> -p <password> getsvcreport > "$TSR_FOLDER/TSR_$IP.xml"
    if [[ $? -eq 0 ]]; then
        echo "TSR saved: $TSR_FOLDER/TSR_$IP.xml"
    else
        echo "Failed to generate TSR for $IP"
    fi
done < "$IP_LIST"
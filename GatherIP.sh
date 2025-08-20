#!/bin/bash

# Usage: ./GatherIP.sh <mac_list_file> <output_file>

if [ "$#" -ne 2 ]; then
	echo "Usage: $0 <mac_list_file> <output_file>"
	exit 1
fi

MAC_LIST_FILE="$1"
OUTPUT_FILE="$2"

# Check if MAC address list file exists
if [ ! -f "$MAC_LIST_FILE" ]; then
	echo "Error: MAC address list file '$MAC_LIST_FILE' does not exist."
	exit 2
fi

# Run nmap ping scan and save output
nmap -sn 10.4.4.0/23 > nmap_output.txt

# Extract IP and MAC pairs from nmap output
awk '/Nmap scan report/{ip=$NF} /MAC Address:/{print ip, $3}' nmap_output.txt > ip_mac_pairs.txt

# Find IPs with MACs in the provided list
grep -Ff "$MAC_LIST_FILE" ip_mac_pairs.txt | awk '{print $1}' > "$OUTPUT_FILE"

# Output MAC addresses that could not be matched
matched_macs=$(awk '{print $2}' ip_mac_pairs.txt | grep -Ff "$MAC_LIST_FILE" | sort | uniq)
unmatched_macs=$(grep -v -F "$matched_macs" "$MAC_LIST_FILE" | sort | uniq)
if [ -n "$unmatched_macs" ]; then
	echo "MAC addresses not found in scan:"
	echo "$unmatched_macs"
else
	echo "All MAC addresses matched."
fi

echo "Matching IPs saved to $OUTPUT_FILE"

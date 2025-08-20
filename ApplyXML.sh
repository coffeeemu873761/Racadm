# ...existing code...
#!/bin/bash
# Usage: ./ApplyXML.sh <ip_list_file> <xml_file>

if [ "$#" -ne 2 ]; then
	echo "Usage: $0 <ip_list_file> <xml_file>"
	exit 1
fi


IP_LIST_FILE="$1"
XML_FILE="$2"

# Read username and password from Secrets.txt
SECRETS_FILE="$(dirname "$0")/Secrets.txt"
if [ ! -f "$SECRETS_FILE" ]; then
	echo "Error: Secrets file '$SECRETS_FILE' does not exist."
	exit 4
fi
USERNAME=$(grep '^username=' "$SECRETS_FILE" | cut -d'=' -f2)
PASSWORD=$(grep '^password=' "$SECRETS_FILE" | cut -d'=' -f2)

if [ ! -f "$IP_LIST_FILE" ]; then
	echo "Error: IP list file '$IP_LIST_FILE' does not exist."
	exit 2
fi
if [ ! -f "$XML_FILE" ]; then
	echo "Error: XML file '$XML_FILE' does not exist."
	exit 3
fi


# Check power status for all devices
all_on=true
while read -r ip; do
	echo "Checking power status of $ip..."
	power_status=$(racadm -r "$ip" -u "$USERNAME" -p "$PASSWORD" getsysinfo | grep -i 'Power State' | awk -F: '{print $2}' | xargs)
	echo "$ip Power State: $power_status"
	if [[ "$power_status" != "ON" ]]; then
		all_on=false
	fi
done < "$IP_LIST_FILE"

if [ "$all_on" = true ]; then
	echo "All devices are powered ON. Applying XML to all devices..."
	while read -r ip; do
		echo "Applying XML to $ip..."
		racadm -r "$ip" -u "$USERNAME" -p "$PASSWORD" config -f "$XML_FILE"
	done < "$IP_LIST_FILE"
	echo "XML application complete."
else
	echo "Not all devices are powered ON."
	read -p "Do you want to continue applying XMLs to the remaining IPs? (y/n): " choice
	if [[ "$choice" =~ ^[Yy]$ ]]; then
		while read -r ip; do
			echo "Applying XML to $ip..."
			racadm -r "$ip" -u "$USERNAME" -p "$PASSWORD" config -f "$XML_FILE"
		done < "$IP_LIST_FILE"
		echo "XML application complete."
	else
		echo "Operation cancelled by user. XMLs not applied."
	fi
fi

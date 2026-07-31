#!/bin/bash

DEVICE="/org/freedesktop/UPower/devices/mouse_dev_CA_0F_90_FA_2D_30"

for i in {1..10}; do
    info=$(upower -i "$DEVICE" 2>/dev/null)

    present=$(echo "$info" | awk '/present:/ {print $2}')
    battery=$(echo "$info" | awk '/percentage:/ {print $2}')

    # Hide if disconnected
    if [ "$present" != "yes" ]; then
        echo ""
        exit
    fi

    # Wait for fake 100% after reconnect
    if [ "$battery" != "100%" ] && [ "$battery" != "0%" ] && [ -n "$battery" ]; then
        echo "󰍽 $battery"
        exit
    fi

    sleep 1
done

# If it never gets a valid value, hide it
echo ""

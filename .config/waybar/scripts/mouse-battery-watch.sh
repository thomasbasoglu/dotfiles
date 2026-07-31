#!/bin/bash

while true; do
    upower --monitor | while read -r line; do
        pkill -RTMIN+8 waybar
    done
done

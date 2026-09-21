#!/bin/bash
if pgrep -x nwg-drawer > /dev/null; then
    nwg-drawer -close
else
    nwg-drawer -k &
fi

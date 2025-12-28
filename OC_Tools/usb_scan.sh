#!/usr/bin/env bash

# usb_scan.sh
# Runs USBMap tool logic

WORKDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
USBMAP_LOGIC="$WORKDIR/Utilities/ZOU/USBMap_Logic/USBMap"

if [ ! -f "$USBMAP_LOGIC" ]; then
    echo "[!] USBMap logic not found in Utilities/ZOU. Extracting..."
    unzip -o "$WORKDIR/Utilities/Tools to create modify extract etc/USBMap.zip" -d "$WORKDIR/Utilities/ZOU/USBMap_Logic" > /dev/null
fi

chmod +x "$USBMAP_LOGIC"
"$USBMAP_LOGIC"

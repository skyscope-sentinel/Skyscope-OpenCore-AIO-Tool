#!/usr/bin/env bash

# ssdt_generator.sh
# Runs SSDTTime to generate ACPI patches

WORKDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SSDT_LOGIC="$WORKDIR/Utilities/ZOU/SSDTTime/SSDTTime-master/SSDTTime.command"

if [ ! -f "$SSDT_LOGIC" ]; then
    echo "[!] SSDTTime logic not found in Utilities/ZOU. Extracting..."
    unzip -o "$WORKDIR/Utilities/Tools to create modify extract etc/SSDTTime.zip" -d "$WORKDIR/Utilities/ZOU/SSDTTime" > /dev/null
fi

chmod +x "$SSDT_LOGIC"
"$SSDT_LOGIC"

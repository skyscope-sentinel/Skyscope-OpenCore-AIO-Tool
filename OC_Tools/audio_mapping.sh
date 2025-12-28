#!/usr/bin/env bash

# audio_mapping.sh
# Detects audio codec and suggests layout-ids

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}[*] Scanning for Audio Codecs...${NC}"

# Try ioreg first
CODEC_ID=$(ioreg -rxn IOHDACodecDevice | grep VendorID | awk '{ print $4 }' | sed 's/ffffffff//' | head -n 1)

if [ -z "$CODEC_ID" ]; then
    echo -e "${RED}[!] No HDA Codec detected via ioreg. Checking system_profiler...${NC}"
    system_profiler SPAudioDataType | grep "Device:" -A 5
else
    echo -e "${GREEN}[+] Detected Codec VendorID: $CODEC_ID${NC}"
    echo "Common Layout-IDs for Realtek (ALC887/897/1220): 1, 11, 66, 99"
    echo "Inject 'alcid=1' (or your choice) into boot-args in config.plist"
fi

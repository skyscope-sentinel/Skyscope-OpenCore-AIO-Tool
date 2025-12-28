#!/usr/bin/env bash

# full_config.sh
# Orchestrates a full tailored OpenCore build

WORKDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOGIC_PY="$WORKDIR/Utilities/ZOU/zou_logic.py"
BUILD_DIR="$WORKDIR/Zenith_Build"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${GREEN}[*] Starting Full 100% Tailored Build...${NC}"

function download_kext() {
    local repo="$1"
    local query="$2"
    local lastests=($(curl -s "https://api.github.com/repos/${repo}/releases/latest" | grep browser_download_url | cut -d '"' -f 4 | grep "${query}"))
    local link="${lastests[0]}"
    for l in "${lastests[@]}"; do
        if [[ "${l}" == *RELEASE* ]]; then
            link=$l
            break
        fi
    done
    echo -e "${BLUE}[*] downloading $(basename $link)...${NC}"
    curl -O -L --progress-bar "$link"
}

mkdir -p "$BUILD_DIR/EFI/OC/Kexts"
mkdir -p "$BUILD_DIR/EFI/OC/ACPI"
mkdir -p "$BUILD_DIR/EFI/OC/Drivers"

cd "$BUILD_DIR"

echo -e "${BLUE}[*] Fetching OpenCore and Essential Kexts...${NC}"
download_kext "acidanthera/Lilu" "Lilu"
download_kext "acidanthera/VirtualSMC" "VirtualSMC"
download_kext "acidanthera/WhateverGreen" "WhateverGreen"
download_kext "acidanthera/AppleALC" "AppleALC"
download_kext "acidanthera/RestrictEvents" "RestrictEvents"
download_kext "acidanthera/OpenCorePkg" "OpenCore"

echo -e "${BLUE}[*] Extracting components...${NC}"
for f in *.zip; do unzip -o "$f" > /dev/null; done

# Structure the EFI
cp -r X64/EFI/* "$BUILD_DIR/EFI/"
cp X64/Docs/Sample.plist "$BUILD_DIR/EFI/OC/config.plist"

# Consolidate kexts
find . -name "*.kext" -type d -not -path "*dSYM*" -exec mv {} "$BUILD_DIR/EFI/OC/Kexts/" \;

echo -e "${BLUE}[*] Running Zenith-Omega Intelligence for Tailoring...${NC}"
python3 "$LOGIC_PY" "$BUILD_DIR/EFI/OC/config.plist"

echo -e "${GREEN}[+] 100% Tailored OpenCore EFI created at: $BUILD_DIR/EFI${NC}"

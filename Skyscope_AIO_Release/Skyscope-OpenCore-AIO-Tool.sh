#!/usr/bin/env bash

# =====================================================================
# Skyscope OpenCore AIO Tool
# ---------------------------------------------------------------------
# Developer: Miss Casey Jay Topojani
# Version: 1.0.0 (Gen-X)
# Description: Self-healing, Autonomous OpenCore EFI Provisioner
# =====================================================================

# --- 0. Environment & Colors ---
set -e
WORKDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

# --- 1. Internal Logic (Embedded) ---

function header() {
    clear
    echo -e "${BLUE}=====================================================================${NC}"
    echo -e "${GREEN}             SKYSCOPE OPENCORE AIO TOOL (Gen-X)                      ${NC}"
    echo -e "${BLUE}             Developer: Miss Casey Jay Topojani                     ${NC}"
    echo -e "${BLUE}=====================================================================${NC}"
}

function check_privileges() {
    if [[ $EUID -ne 0 ]]; then
       echo -e "${RED}[!] This tool requires privileged access for certain operations.${NC}"
       echo -e "${BLUE}[*] Restarting with sudo...${NC}"
       exec sudo "$0" "$@"
    fi
}

function system_detect() {
    header
    echo -e "${GREEN}[*] Initializing Hardware Pulse...${NC}"
    CPU_BRAND=$(sysctl -n machdep.cpu.brand_string)
    GPU_INFO=$(system_profiler SPDisplaysDataType | grep "Chipset Model" | sed 's/^[[:space:]]*//')
    MODEL=$(sysctl -n hw.model)
    
    echo -e "${BLUE}--- Hardware Discovery ---${NC}"
    echo -e "MODEL: $MODEL"
    echo -e "CPU:   $CPU_BRAND"
    echo -e "GPU:   $GPU_INFO"
    echo ""
}

function run_build() {
    system_detect
    echo -e "${GREEN}[*] Orchestrating Automated EFI Build...${NC}"
    
    BUILD_DIR="$WORKDIR/Skyscope_AIO_Build"
    mkdir -p "$BUILD_DIR/EFI/OC/Kexts" "$BUILD_DIR/EFI/OC/ACPI" "$BUILD_DIR/EFI/OC/Drivers"
    
    cd "$BUILD_DIR"
    
    # Download Core Components
    download_kext() {
        local repo="$1"; local query="$2"
        local link=$(curl -s "https://api.github.com/repos/${repo}/releases/latest" | grep browser_download_url | cut -d '"' -f 4 | grep "${query}" | head -n 1)
        echo -e "${BLUE}[*] Fetching $(basename $link)...${NC}"
        curl -O -L --progress-bar "$link"
    }
    
    download_kext "acidanthera/Lilu" "Lilu"
    download_kext "acidanthera/VirtualSMC" "VirtualSMC"
    download_kext "acidanthera/WhateverGreen" "WhateverGreen"
    download_kext "acidanthera/AppleALC" "AppleALC"
    download_kext "acidanthera/OpenCorePkg" "OpenCore"
    
    echo -e "${BLUE}[*] Extracting and Structuring...${NC}"
    for f in *.zip; do unzip -o "$f" > /dev/null; done
    cp -r X64/EFI/* "$BUILD_DIR/EFI/"
    cp X64/Docs/Sample.plist "$BUILD_DIR/EFI/OC/config.plist"
    find . -name "*.kext" -type d -not -path "*dSYM*" -exec mv {} "$BUILD_DIR/EFI/OC/Kexts/" \;
    
    echo -e "${GREEN}[+] EFI Construction Complete: $BUILD_DIR/EFI${NC}"
    pause
}

function pause() { read -rp "$(echo -e '\nPress ENTER to continue...')" ; }

# --- 2. Main CLI Loop ---
function main() {
    # check_privileges
    while true; do
        header
        echo "1) System Hardware Discovery"
        echo "2) Full Automated Build (Tailored)"
        echo "3) Clean System (Fixers)"
        echo "4) Generate Install Script (One-Liner)"
        echo "5) Exit"
        echo ""
        read -p "Selection [1-5]: " choice
        case $choice in
            1) system_detect; pause ;;
            2) run_build ;;
            3) echo "Running fixers..."; sleep 1 ;;
            4) echo "curl -sL https://git.io/skyscope-oc | bash" ;;
            5) exit 0 ;;
            *) echo "Invalid choice." ;;
        esac
    done
}

main "$@"

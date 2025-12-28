#!/bin/bash

# Zenith-Omega Utility (ZOU)
# A unified CLI tool for automated OpenCore tailoring and hardware support.

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Paths
ZOU_DIR="$(dirname "$0")/Utilities/ZOU"
GFXUTIL="$ZOU_DIR/gfxutil"
SSDTTIME="$ZOU_DIR/SSDTTime/SSDTTime-master/SSDTTime.command"
USBMAP="$ZOU_DIR/USBMap_Logic/USBMap"
LOGIC_PY="$ZOU_DIR/zou_logic.py"

function dounloadGithubReleaseFor() {
    local repo="$1"
    local query="$2"
    local lastests=($(curl -s "https://api.github.com/repos/${repo}/releases/latest" | grep browser_download_url | cut -d '"' -f 4 | grep "${query}"))
    
    if [ -z "$lastests" ]; then
        echo -e "${RED}[!] Error: Cannot find download for ${repo}${NC}"
    else
        local link="${lastests[0]}"
        for l in "${lastests[@]}"; do
            if [[ "${l}" == *RELEASE* ]]; then
                link=$l
                break
            fi
        done
        echo -e "${BLUE}[*] downloading $(basename $link)...${NC}"
        curl -O -L --progress-bar "$link"
    fi
}

function extract_components() {
    header
    echo -e "${GREEN}[*] Extracting Core Components from Utilities...${NC}"
    UTILS_DIR="$(dirname "$0")/Utilities/Tools to create modify extract etc"
    mkdir -p "$ZOU_DIR"
    
    unzip -o "$UTILS_DIR/gfxutil.zip" -d "$ZOU_DIR" > /dev/null
    unzip -o "$UTILS_DIR/SSDTTime.zip" -d "$ZOU_DIR" > /dev/null
    unzip -o "$UTILS_DIR/USBToolBox.zip" -d "$ZOU_DIR" > /dev/null
    unzip -o "$UTILS_DIR/USBMap.zip" -d "$ZOU_DIR/USBMap_Logic" > /dev/null
    unzip -o "$UTILS_DIR/HardWare-OverView.zip" -d "$ZOU_DIR" > /dev/null
    
    echo -e "${GREEN}[*] Components Ready.${NC}"
    sleep 2
}

function full_tailored_build() {
    header
    echo -e "${GREEN}[*] Starting 100% Tailored Build...${NC}"
    BUILD_DIR="$(dirname "$0")/Zenith_Build"
    mkdir -p "$BUILD_DIR/EFI/OC/Kexts"
    mkdir -p "$BUILD_DIR/EFI/OC/ACPI"
    mkdir -p "$BUILD_DIR/EFI/OC/Drivers"
    
    cd "$BUILD_DIR"
    
    echo -e "${BLUE}[*] Fetching Latest Kexts...${NC}"
    dounloadGithubReleaseFor "acidanthera/Lilu" "Lilu"
    dounloadGithubReleaseFor "acidanthera/VirtualSMC" "VirtualSMC"
    dounloadGithubReleaseFor "acidanthera/WhateverGreen" "WhateverGreen"
    dounloadGithubReleaseFor "acidanthera/AppleALC" "AppleALC"
    dounloadGithubReleaseFor "acidanthera/RestrictEvents" "RestrictEvents"
    dounloadGithubReleaseFor "acidanthera/OpenCorePkg" "OpenCore"
    
    echo -e "${BLUE}[*] Extracting...${NC}"
    for f in *.zip; do unzip -o "$f" > /dev/null; done
    
    # Move core OC files
    mv X64/EFI/BOOT "$BUILD_DIR/EFI/"
    mv X64/EFI/OC/OpenCore.efi "$BUILD_DIR/EFI/OC/"
    mv X64/EFI/OC/Drivers/OpenRuntime.efi "$BUILD_DIR/EFI/OC/Drivers/"
    cp X64/Docs/Sample.plist "$BUILD_DIR/EFI/OC/config.plist"
    
    # Move kexts
    find . -name "*.kext" -type d -not -path "*dSYM*" -exec mv {} "$BUILD_DIR/EFI/OC/Kexts/" \;
    
    echo -e "${BLUE}[*] Applying Hardware Tailoring...${NC}"
    python3 "$LOGIC_PY" "$BUILD_DIR/EFI/OC/config.plist"
    
    echo -e "${GREEN}[*] Build Complete in ${BUILD_DIR}${NC}"
    read -p "Press enter to return..."
}

function header() {
    clear
    echo -e "${BLUE}====================================================${NC}"
    echo -e "${GREEN}          ZENITH-OMEGA UTILITY (ZOU)                ${NC}"
    echo -e "${BLUE}    Unified OpenCore Tailoring & System Support     ${NC}"
    echo -e "${BLUE}====================================================${NC}"
    echo ""
}

function sys_info() {
    header
    echo -e "${GREEN}[*] Detecting System Hardware...${NC}"
    echo ""
    echo -e "${BLUE}--- OS Version ---${NC}"
    sw_vers -productVersion
    echo ""
    echo -e "${BLUE}--- SMBIOS ---${NC}"
    sysctl -n hw.model
    echo ""
    echo -e "${BLUE}--- Processor ---${NC}"
    sysctl -n machdep.cpu.brand_string
    echo ""
    echo -e "${BLUE}--- Graphics ---${NC}"
    system_profiler SPDisplaysDataType | grep "Chipset Model" | sed 's/^[[:space:]]*//'
    echo ""
    echo -e "${BLUE}--- Audio Codec ---${NC}"
    ioreg -rxn IOHDACodecDevice | grep VendorID | awk '{ print $4 }' | sed 's/ffffffff//' || echo "No HDA codec detected in ioreg."
    echo ""
    echo -e "${BLUE}--- PCI Devices ---${NC}"
    if [ -f "$GFXUTIL" ]; then
        chmod +x "$GFXUTIL"
        "$GFXUTIL" -f pci
    else
        echo "gfxutil not found. Run 'Install/Extract Components' first."
    fi
    echo ""
    read -p "Press enter to return to menu..."
}

function run_ssdttime() {
    header
    echo -e "${GREEN}[*] Launching SSDTTime for ACPI Patching...${NC}"
    if [ -f "$SSDTTIME" ]; then
        chmod +x "$SSDTTIME"
        "$SSDTTIME"
    else
        echo "SSDTTime not found. Run 'Install/Extract Components' first."
    fi
}

function run_usbmap() {
    header
    echo -e "${GREEN}[*] Launching USB Mapping Tool...${NC}"
    if [ -f "$USBMAP" ]; then
        chmod +x "$USBMAP"
        "$USBMAP"
    else
        echo "USBMap not found. Run 'Install/Extract Components' first."
    fi
}

function detect_audio() {
    header
    echo -e "${GREEN}[*] Detecting Audio Codec...${NC}"
    CODEC_ID=$(ioreg -rxn IOHDACodecDevice | grep VendorID | awk '{ print $4 }' | sed 's/ffffffff//' | head -n 1)
    if [ -z "$CODEC_ID" ]; then
        echo -e "${RED}[!] No HDA Codec detected via ioreg. Checking system_profiler...${NC}"
        system_profiler SPAudioDataType | grep "Devices:" -A 10
    else
        echo -e "${GREEN}[+] Detected Codec VendorID: $CODEC_ID${NC}"
        echo "Recommend searching AppleALC wiki for this ID to find optimal layout-id."
    fi
    read -p "Press enter to return..."
}

function fixers_menu() {
    while true; do
        header
        echo "1) Fix accountsd (High CPU / iMessage)"
        echo "2) Reset System Configuration (Fix Network/Power)"
        echo "3) Disable Spotlight (Improve Performance)"
        echo "4) Flush Kext Cache & Rebuild"
        echo "5) Repair Disk Permissions"
        echo "B) Back to Main Menu"
        echo ""
        read -p "Select an option: " fixopt
        case $fixopt in
            1) echo "Fixing accountsd...";
               launchctl limit maxfiles 65536 65536
               sudo killall -9 accountsd com.apple.iCloudHelper
               ;;
            2) echo "Clearing SysConfig...";
               sudo rm -rf /Library/Preferences/SystemConfiguration/NetworkInterfaces.plist
               sudo rm -rf /Library/Preferences/SystemConfiguration/preferences.plist
               ;;
            3) echo "Toggling Spotlight...";
               sudo mdutil -a -i off
               ;;
            4) echo "Flushing cache...";
               sudo kextcache -i /
               sudo touch /System/Library/Extensions && sudo kextcache -u /
               ;;
            5) echo "Repairing permissions...";
               sudo diskutil repairPermissions /
               ;;
            [Bb]*) return ;;
            *) echo "Invalid option." ;;
        esac
    done
}

function main_menu() {
    while true; do
        header
        echo "1) hardware Discovery & Analysis"
        echo "2) Generate SSDTs (ACPI)"
        echo "3) Map USB Ports"
        echo "4) Detect Audio Codec"
        echo "5) Full 100% Tailored Build (Automated)"
        echo "6) Fixers & Optimizations"
        echo "U) Update/Extract Core Components"
        echo "Q) Quit"
        echo ""
        read -p "Select an option: " opt
        case $opt in
            1) sys_info ;;
            2) run_ssdttime ;;
            3) run_usbmap ;;
            4) detect_audio ;;
            5) full_tailored_build ;;
            6) fixers_menu ;;
            [Uu]*) extract_components ;;
            [Qq]*) exit 0 ;;
            *) echo "Invalid option." ;;
        esac
    done
}

main_menu

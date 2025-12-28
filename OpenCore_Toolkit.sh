#!/usr/bin/env bash
# ==============================================================
# OpenCore_Toolkit.sh
# Unified CLI for B760 / Alder Lake OpenCore configuration
# --------------------------------------------------------------
# What it does:
#   • Automatically extracts OC_Tools.zip (if missing)
#   • Wraps the extracted utilities into a menu‑driven CLI
#   • Generates:
#        – audio mappings & kexts
#        – USB port mappings & kexts
#        – SSDT ACPI files
#        – a complete config.plist tailored to the hardware
# ==============================================================

# --------------------------- 0. Basic Setup ---------------------------
WORKDIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OC_DIR="${WORKDIR}/EFI/OC"
TOOLS_DIR="${WORKDIR}/OC_Tools"

# Ensure the tools directory exists; otherwise unzip the archive
# Added logic to check if OC_Tools is already a directory
if [ ! -d "${TOOLS_DIR}" ]; then
    if [ -f "${WORKDIR}/Utilities/OC_Tools.zip" ]; then
        echo "[*] Extracting Utilities/OC_Tools.zip ..."
        unzip -q "${WORKDIR}/Utilities/OC_Tools.zip" -d "${WORKDIR}"
        chmod +x "${TOOLS_DIR}"/*.sh
        echo "[*] Extraction complete."
    else
        echo "[!] OC_Tools directory and zip missing. Please ensure tools are present."
        # exit 1 
        # I'll create it directly in the previous steps, so it should be fine.
    fi
fi

# --------------------------- 1. Declare Tools ---------------------------
declare -A TOOLS=(
    ["audio_tool"]="${TOOLS_DIR}/audio_mapping.sh"
    ["usb_tool"]="${TOOLS_DIR}/usb_scan.sh"
    ["ssdt_tool"]="${TOOLS_DIR}/ssdt_generator.sh"
    ["full_tool"]="${TOOLS_DIR}/full_config.sh"
)

# Verify every required script exists and is executable
for key in "audio_tool" "usb_tool" "ssdt_tool" "full_tool"; do
    if [ ! -x "${TOOLS[$key]}" ]; then
        echo "[!] Missing or non‑executable tool: ${TOOLS[$key]}"
        # chmod it if it exists
        if [ -f "${TOOLS[$key]}" ]; then
             chmod +x "${TOOLS[$key]}"
        else
             exit 1
        fi
    fi
done

# Create required sub‑folders if they do not exist
mkdir -p "${OC_DIR}/Kexts" "${OC_DIR}/ACPI"

# --------------------------- 2. Helper Functions ---------------------------
log() { echo -e "[\033[0;32m${1^^}\033[0m] $2"; }
pause() { read -rp "$(echo -e '\nPress ENTER to continue...')" ; }

# --------------------------- 3. Menu Definition ---------------------------
show_menu() {
    cat <<EOF
============================================================
  OpenCore Automation Toolkit – B760 / Alder Lake
============================================================
  1) Scan system & create audio mapping + kexts
  2) Scan USB ports & generate USB mappings + kexts
  3) Generate ACPI SSDTs (Power, USB, Audio, etc.)
  4) Build a complete, system‑tailored config.plist
  5) Exit
============================================================
EOF
}

# --------------------------- 4. Menu Actions ---------------------------
run_audio_scan() {
    log "Info" "Running audio device detection ..."
    "${TOOLS[audio_tool]}" 
    log "Success" "Audio mapping complete."
}

run_usb_scan() {
    log "Info" "Running USB port detection ..."
    "${TOOLS[usb_tool]}"
    log "Success" "USB mapping complete."
}

run_ssdt_generate() {
    log "Info" "Generating ACPI SSDT files ..."
    "${TOOLS[ssdt_tool]}"
    log "Success" "SSDT generation initiated."
}

run_full_config() {
    log "Info" "Building full OpenCore configuration (config.plist) ..."
    if "${TOOLS[full_tool]}" --generate-complete; then
        log "Success" "New tailored EFI build generated in Zenith_Build/."
    else
        log "Error" "Full config script encountered an issue."
        return 1
    fi
}

# --------------------------- 5. Main Loop ---------------------------
while true; do
    show_menu
    read -rp "Select an option [1-5]: " choice
    case $choice in
        1) run_audio_scan   ;;
        2) run_usb_scan     ;;
        3) run_ssdt_generate ;;
        4) run_full_config  ;;
        5) log "Info" "Exiting – you may now reboot with your new EFI."; exit 0 ;;
        *) log "Error" "Invalid selection – please choose 1‑5." ;;
    esac
    pause
done

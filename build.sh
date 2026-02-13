#!/bin/bash

# Stop execution strictly on logic errors, but we handle command errors manually for custom messages
# set -e 

ROOT_DIR=$(pwd)
BINS_DIR="$ROOT_DIR/bins"
RECOVERY_DIR="$ROOT_DIR/recovery"

# --- Colors ---
CYAN='\033[0;36m'
GREEN='\033[0;92m'
RED='\033[0;91m'
NC='\033[0m' # No Color

mkdir -p "$BINS_DIR"

function show_version() {
    if [[ ! -f release.json ]]; then
        echo -e "${RED}release.json not found!${NC}"
        exit 1
    fi
    VERSION=$(jq -r '.version' release.json)
    DATE=$(jq -r '.date' release.json)
    echo "$VERSION $DATE"
}

function build_project() {
    SECUREBOOT=""

    # Parse arguments
    for arg in "$@"; do
        case $arg in
            --secureboot:*)
                SECUREBOOT="${arg#--secureboot:}"
                ;;
            *)
                ;;
        esac
    done

    if [[ -n "$SECUREBOOT" ]]; then
        export SECURE_BOOT_SIGNING_KEY="$SECUREBOOT"
        echo -e "${CYAN}Secure boot enabled: $SECUREBOOT${NC}"
    fi

    # --- Build Main System ---
    echo ""
    echo -e "${CYAN}[INFO] Building System and Bootloader...${NC}"
    
    # Clean silently
    idf.py clean > /dev/null 2>&1
    
    # Build
    idf.py build
    if [ $? -ne 0 ]; then
        echo ""
        echo -e "${RED}[ERROR] Main System build failed!${NC}"
        exit 1
    fi
    echo -e "${GREEN}[OK] Main System built successfully.${NC}"

    # --- Build Recovery ---
    echo ""
    echo -e "${CYAN}[INFO] Building Recovery...${NC}"
    
    cd "$RECOVERY_DIR" || exit 1
    idf.py clean > /dev/null 2>&1
    
    idf.py build
    if [ $? -ne 0 ]; then
        cd "$ROOT_DIR"
        echo ""
        echo -e "${RED}[ERROR] Recovery build failed!${NC}"
        exit 1
    fi
    echo -e "${GREEN}[OK] Recovery built successfully.${NC}"

    # --- Copy Binaries ---
    echo ""
    echo -e "${CYAN}[INFO] Copying binaries to bins/...${NC}"

    # Copy recovery
    cp build/quietos_recovery.bin "$BINS_DIR/" 2>/dev/null

    cd "$ROOT_DIR"
    # Copy main system files
    cp build/bootloader/bootloader.bin "$BINS_DIR/" 2>/dev/null
    cp build/partition_table/partition-table.bin "$BINS_DIR/" 2>/dev/null
    cp build/quietos_system.bin "$BINS_DIR/" 2>/dev/null

    # Check if files exist to confirm copy success
    if [[ -f "$BINS_DIR/quietos_system.bin" && -f "$BINS_DIR/quietos_recovery.bin" ]]; then
         echo ""
         echo -e "${GREEN}[SUCCESS] Done! All files are in: $BINS_DIR${NC}"
         exit 0
    else
         echo -e "${RED}[ERROR] Failed to copy some binaries!${NC}"
         exit 1
    fi
}

# Main execution logic
if [ "$1" = "version" ]; then
    show_version
elif [ "$1" = "build" ]; then
    shift
    build_project "$@"
else
    echo "Usage: $0 {version|build [--secureboot:<file>]}"
    exit 1
fi
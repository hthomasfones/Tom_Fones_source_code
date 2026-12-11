#!/bin/bash

# Synchronize the MAD FPGA Vivado project
# with the local GitHub repository.

set -e

SRC="$HOME/vivado_fpga/maddevice0_dev_sgdma_msi"
GITROOT="$HOME/GIT/Tom_Fones_source_code"
DST="$GITROOT/Mad_Simulation_and_Firmware_Dev/Mad_Hardware_Device"

# Optional dry run
DRYRUN=()

if [ "${1:-}" == "--dry-run" ]; then
    DRYRUN=(--dry-run)
    echo "DRY RUN - No files will be modified."
fi

# Do not execute as root
if [ "$EUID" -eq 0 ]; then
    echo "ERROR: Do not execute this script with sudo."
    exit 1
fi

# Verify Git repository
if [ ! -d "$GITROOT/.git" ]; then
    echo "ERROR: Git repository not found: $GITROOT"
    exit 1
fi

# Verify source directory
if [ ! -d "$SRC" ]; then
    echo "ERROR: Source directory not found: $SRC"
    exit 1
fi

# Verify Vivado project
if [ ! -f "$SRC/maddevice0.xpr" ]; then
    echo "ERROR: Vivado project file not found."
    exit 1
fi

# Verify destination directory
if [ ! -d "$DST" ]; then
    echo "ERROR: Destination directory not found: $DST"
    exit 1
fi

# Exclude generated Vivado files and build artifacts
OPTIONS=(
    -avc
    --itemize-changes
    --exclude='.git'
    --exclude='.Xil/'
    --exclude='*.runs/'
    --exclude='*.cache/'
    --exclude='*.gen/'
    --exclude='*.hw/'
    --exclude='*.sim/'
    --exclude='*.ip_user_files/'
    --exclude='*.bit'
    --exclude='*.bin'
    --exclude='*.ltx'
    --exclude='*.dcp'
    --exclude='*.wdb'
    --exclude='*.jou'
    --exclude='*.log'
    --exclude='*.str'
    --exclude='*.backup.*'
    --exclude='*.o'
    --exclude='*.ko'
    --exclude='*.mod'
    --exclude='*.mod.c'
    --exclude='*.cmd'
    --exclude='*.o.d'
    --exclude='Module.symvers'
    --exclude='modules.order'
    --exclude='.tmp_versions/'
    --exclude='*.bak'
    --exclude='*~'
    --exclude='*.swp'
    --exclude='*.swo'
    --exclude='__pycache__/'
    --exclude='*.pyc'
    --exclude='*.pyo'
)

echo
echo "========================================"
echo "Synchronizing MAD FPGA project"
echo "========================================"
echo
echo "Source:      $SRC"
echo "Destination: $DST"
echo

rsync "${OPTIONS[@]}" "${DRYRUN[@]}" \
      --exclude='*.orig' \
      --exclude='*.b4_ila_removal' \
    "$SRC/" \
    "$DST/"

echo
echo "========================================"
echo "Git repository status"
echo "========================================"
echo

cd "$GITROOT"

git status --short -- "$DST"

echo
echo "========================================"

if [ "${1:-}" == "--dry-run" ]; then
    echo "Dry run complete. No files modified."
else
    echo "FPGA project synchronization complete."
fi

echo "========================================"

exit 0


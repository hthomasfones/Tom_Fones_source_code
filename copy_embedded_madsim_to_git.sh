
#!/bin/bash

# Synchronize the embedded MAD simulation project
# with the local GitHub repository.

set -e

SRC="$HOME/GIT/yocto/poky"
GITROOT="$HOME/GIT/Tom_Fones_source_code"
DST="$GITROOT/Mad_Simulation_and_Firmware_Dev/madsim_embedded"

# Required custom Yocto layers
FOLDERS=(
    meta-custom-mods
    meta-custom-apps
    meta-custom-scripts
)

# Optional custom BSP layers
OPTIONAL_FOLDERS=(
    meta-qemu-arm64-bsp
    meta-beagleplay-bsp
)

# Optional synchronization arguments
DRYRUN=()
DELETE=()

for ARG in "$@"; do
    case "$ARG" in
        --dry-run)
            DRYRUN=(--dry-run)
            ;;
        --delete)
            DELETE=(--delete)
            ;;
        *)
            echo "ERROR: Unknown argument: $ARG"
            exit 1
            ;;
    esac
done

if [ ${#DRYRUN[@]} -ne 0 ]; then
    echo "DRY RUN - No files will be modified."
fi

if [ ${#DELETE[@]} -ne 0 ]; then
    echo "DELETE MODE - Remove obsolete destination layer files."
fi

# Do not run as root
if [ "$EUID" -eq 0 ]; then
    echo "ERROR: Do not run this script as root."
    exit 1
fi

# Verify Git repository
if [ ! -d "$GITROOT/.git" ]; then
    echo "ERROR: Git repository not found."
    exit 1
fi

# Verify destination
if [ ! -d "$DST" ]; then
    echo "ERROR: Destination not found: $DST"
    exit 1
fi

# Verify required source folders
for FOLDER in "${FOLDERS[@]}"; do
    if [ ! -d "$SRC/$FOLDER" ]; then
        echo "ERROR: Source not found: $SRC/$FOLDER"
        exit 1
    fi
done

# Common rsync options
OPTIONS=(
    -avc
    --itemize-changes
    --exclude='.git'
    --exclude='*.o'
    --exclude='*.ko'
    --exclude='*.mod'
    --exclude='*.mod.c'
    --exclude='*.cmd'
    --exclude='*.o.d'
    --exclude='*.a'
    --exclude='Module.symvers'
    --exclude='modules.order'
    --exclude='.tmp_versions/'
    --exclude='*.log'
    --exclude='*.bak'
    --exclude='*~'
    --exclude='*.swp'
    --exclude='*.swo'
    --exclude='__pycache__/'
    --exclude='*.pyc'
    --exclude='tmp/'
    --exclude='downloads/'
    --exclude='sstate-cache/'
    --exclude='cache/'
    --exclude='deploy/'
    --exclude='deploy-ti/'
    --exclude='*.wic'
    --exclude='*.wic.xz'
)

# Copy a source directory
copy_folder()
{
    local FOLDER="$1"

    echo
    echo "========================================"
    echo "Synchronizing $FOLDER"
    echo "========================================"

    rsync "${OPTIONS[@]}" "${DRYRUN[@]}" "${DELETE[@]}" \
        "$SRC/$FOLDER/" \
        "$DST/$FOLDER/"
}

# Copy drivers, applications and scripts
for FOLDER in "${FOLDERS[@]}"; do
    copy_folder "$FOLDER"
done

# Copy custom BSP layers if present
for FOLDER in "${OPTIONAL_FOLDERS[@]}"; do
    if [ -d "$SRC/$FOLDER" ]; then
        copy_folder "$FOLDER"
    else
        echo "Skipping absent optional layer: $FOLDER"
    fi
done

# Copy configuration from every Yocto build environment
# Do not automatically delete saved build configurations.
for BUILDDIR in "$SRC"/build*; do

    if [ ! -d "$BUILDDIR/conf" ]; then
        continue
    fi

    BUILDNAME=$(basename "$BUILDDIR")

    echo
    echo "========================================"
    echo "Copying configuration for $BUILDNAME"
    echo "========================================"

    if [ ${#DRYRUN[@]} -eq 0 ]; then
        mkdir -p "$DST/$BUILDNAME/conf"
    fi

    rsync "${OPTIONS[@]}" "${DRYRUN[@]}" \
        --mkpath \
        "$BUILDDIR/conf/" \
        "$DST/$BUILDNAME/conf/"

done

# Display Git repository status
echo
echo "========================================"
echo "Git repository status"
echo "========================================"

cd "$GITROOT"

git status --short -- "$DST"

echo
echo "========================================"

if [ ${#DRYRUN[@]} -ne 0 ]; then
    echo "Dry run complete. No files modified."
else
    echo "Synchronization complete."
fi

echo "========================================"

exit 0


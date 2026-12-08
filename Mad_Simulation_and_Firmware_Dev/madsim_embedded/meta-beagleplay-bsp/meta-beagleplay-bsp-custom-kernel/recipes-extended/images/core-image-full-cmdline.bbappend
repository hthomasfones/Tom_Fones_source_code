# core-image-full-cmdline.bbappend
# alter the bsp package to be flashed onto the SD card
#

# Ensure extlinux.conf exists in DEPLOY_DIR_IMAGE so WIC can copy it via IMAGE_BOOT_FILES
# Make sure we run our helper after rootfs is built but before wic.
ROOTFS_POSTPROCESS_COMMAND += " create_extlinux_conf;"

create_extlinux_conf() {
    install -d ${DEPLOY_DIR_IMAGE}/extlinux

    cat > ${DEPLOY_DIR_IMAGE}/extlinux/extlinux.conf <<EOF
label Yocto Beagley-ai
    linux /Image
    fdtdir /
    fdt /ti/k3-am67a-beagley-ai.dtb
    append console=ttyS2,115200n8 earlycon=ns16550a,mmio32,0x02800000 keep_bootcon loglevel=8 ignore_loglevel consoleblank=0 root=PARTUUID=076c4a2a-02 rootwait rootdelay=10
EOF
}

IMAGE_INSTALL:append = " busybox"

# If some BSP logic injects an overlay you don't have, remove it for THIS machine
KERNEL_DEVICETREE:beagley-ai:remove = "ti/k3-am625-beagley-ai-bcfserial-no-firmware.dtbo"
IMAGE_BOOT_FILES:beagley-ai:remove = "ti/k3-am625-beagley-ai-bcfserial-no-firmware.dtbo"
IMAGE_BOOT_FILES:beagley-ai:remove = "ti/k3-am67a-beagley-ai.dtb"

IMAGE_BOOT_FILES:append:beagley-ai = " \
    tiboot3.bin;tiboot3.bin \
    tispl.bin;tispl.bin \
    u-boot.img;u-boot.img \
    Image;Image \
    k3-am67a-beagley-ai.dtb;ti/k3-am67a-beagley-ai.dtb \
    extlinux/extlinux.conf;extlinux/extlinux.conf \
    "


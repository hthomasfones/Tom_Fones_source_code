
# Only apply on Beagley-ai
COMPATIBLE_MACHINE = "beagley-ai"
PACKAGE_ARCH = "${MACHINE_ARCH}"

# Look for extra files in this layer
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:beagley-ai = " file://k3-am67a-beagley-ai.dts"
#
# Ship our custom DTS alongside the kernel build
###SRC_URI:append:beagleplay = " file://k3-am625-beagleplay-custom-res-mem.dts"

FILES:${KERNEL_PACKAGE_NAME}-image:append = " /boot/dtb"

# Drop the DTS into the kernel source tree where the DTBs are built.
# Use :append:beagleplay so it only runs for this machine.
do_configure:append:beagley-ai() {
    install -Dm0644 ${WORKDIR}/k3-am67a-beagley-ai.dts \
        ${S}/arch/arm64/boot/dts/ti/k3-am67a-beagley-ai.dts  
}

# Make sure the kernel type matches what is copied (Image vs zImage)
KERNEL_IMAGETYPE = "Image"

KERNEL_DEVICETREE:beagley-ai = "ti/k3-am67a-beagley-ai.dtb"

# Build our DTB in addition to the kernel’s standard set
###KERNEL_DEVICETREE:append:beagleplay = " ti/k3-am625-beagleplay-custom-res-mem.dtb"

# Relax a couple of common DTC warnings without replacing upstream flags
DTC_FLAGS:append = " -Wno-unit_address_vs_reg -Wno-simple_bus_reg"


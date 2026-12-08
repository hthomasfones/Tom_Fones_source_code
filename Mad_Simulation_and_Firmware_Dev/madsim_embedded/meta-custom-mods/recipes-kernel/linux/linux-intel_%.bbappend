# Compatible machine assignment for the whole build
COMPATIBLE_MACHINE:append = "|genericx86-64|qemux86-64"

# Provide a defconfig for genericx86-64 so do_kernel_metadata doesn't require a BSP definition
FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append:genericx86-64 = " file://defconfig"
KBUILD_DEFCONFIG:genericx86-64 = "x86_64_defconfig"


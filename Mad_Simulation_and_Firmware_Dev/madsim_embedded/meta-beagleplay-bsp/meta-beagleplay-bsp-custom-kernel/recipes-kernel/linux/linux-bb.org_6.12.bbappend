# Modifying the kernel build

##COMPATIBLE_MACHINE = "beagleplay"
COMPATIBLE_MACHINE = "beagley-ai"

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# Correct max # of CPUs to correct assert in the kernel build
SRC_URI:append = " file://nr-cpus.cfg"

# Fixmap-lite fragment
SRC_URI:append = " file://fixmap-lite.cfg"

SRC_URI:append = " file://0001-bgly-ai-export-contiguous.patch"
#                  file://0001-correct-wb-null-pointer.patch "

# Use customized-saved file derived from .config
###SRC_URI:append = " file://defconfig"

###KERNEL_DEFCONFIG = "defconfig"

KCONFIG_FRAGMENTS:append = " nr-cpus.cfg \
                             fixmap-lite.cfg \
                             "

# (Optional) Make merge behavior deterministic
KCONFIG_MODE = "alldefconfig"

# Ensure the kernel is built with debug symbols
# EXTRA_OEMAKE:append = " KCFLAGS='-g2 -O1' "

KERNEL_IMAGETYPES += "vmlinux"
KERNEL_EXTRA_SYMLINKS += "System.map"

INHIBIT_PACKAGE_STRIP = "1"
INHIBIT_SYSROOT_STRIP = "1"


# Modifying the kernel build

COMPATIBLE_MACHINE = "beagley-ai"
FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

# If any BSP logic tries to add this overlay, drop it for beagley-ai;
# the 6.6 tree does not ship this file, so building it will always fail.
###KERNEL_DEVICETREE:beagley-ai:remove = "ti/k3-j722s-evm-fpdlink-iv-fusion.dtbo"

#Use the saved defconfig file for CONFIG_XXX overrides... 
# the customized-saved file derived from .config
SRC_URI:append = " file://defconfig"
#
KERNEL_DEFCONFIG = "file://defconfig"

# Correct max # of CPUs to correct assert in the kernel build
SRC_URI:append = " file://nr-cpus.cfg"

# Fixmap-lite fragment
SRC_URI:append = " file://fixmap-lite.cfg"
SRC_URI:append = " file://0001-fixmap-relax-build-bug-on.patch"

# Apply config fragments which apply after defconfig
KCONFIG_FRAGMENTS:append = " nr-cpus.cfg \
                             fixmap-lite.cfg \
                             "

#Fix clock incimpatibility
SRC_URI:append = " file://0001-ti-sci-clk-add-k3-compatible.patch"

###SRC_URI:append = " file://0001-correct-wb-null-pointer.patch "
SRC_URI:append = " file://0001-bgly-ai-export-contiguous.patch"

# Only if defconfig is the minimal output of do_savedefconfig:
KCONFIG_MODE = "alldefconfig"

# Ensure the kernel is built with debug symbols
EXTRA_OEMAKE:append = " KCFLAGS='-g2 -O1' "

KERNEL_IMAGETYPES += "vmlinux"
KERNEL_EXTRA_SYMLINKS += "System.map"

INHIBIT_PACKAGE_STRIP = "1"
INHIBIT_SYSROOT_STRIP = "1"


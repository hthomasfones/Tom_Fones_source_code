SUMMARY = "Installs the krash-setup bash script"
DESCRIPTION = "Bash script for kernel module environment setup"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://krash-setup.sh"

PACKAGE_ARCH = "${MACHINE_ARCH}"

S = "${WORKDIR}"

do_install() {
    install -d ${D}${bindir}/scripts/
    install -m 0755 ${S}/krash-setup.sh ${D}${bindir}/scripts/
}

FILES:${PN} += "${bindir}/scripts/krash-setup.sh"


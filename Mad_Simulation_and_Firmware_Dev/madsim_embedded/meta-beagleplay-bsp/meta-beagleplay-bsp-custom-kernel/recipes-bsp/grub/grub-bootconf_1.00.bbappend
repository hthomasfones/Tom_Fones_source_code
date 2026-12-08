FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}/files:"

SRC_URI:append = " file://grub.cfg"

do_install:append() {
    # Put our grub.cfg into the EFI boot dir used by grub-efi
    install -d ${D}/boot/EFI/BOOT
    install -m 0644 ${WORKDIR}/grub.cfg  ${D}/boot/EFI/BOOT/grub.cfg
}

FILES:${PN} += "/boot/EFI/BOOT/grub.cfg"

# *** NEW: deploy a copy into the image deploy directory for WIC ***
#do_deploy:append() {
do_deploy() {
    install -m 0644 ${WORKDIR}/grub.cfg ${DEPLOY_DIR_IMAGE}/grub.cfg
}
#
addtask deploy after do_install


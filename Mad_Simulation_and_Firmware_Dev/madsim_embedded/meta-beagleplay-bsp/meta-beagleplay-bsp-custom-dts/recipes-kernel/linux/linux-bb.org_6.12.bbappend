# MAD reserved-memory support for BeagleY-AI
# Linux kernel 6.12

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:beagley-ai = " \
    file://0001-beagley-ai-madbus-reserved-memory.patch \
"

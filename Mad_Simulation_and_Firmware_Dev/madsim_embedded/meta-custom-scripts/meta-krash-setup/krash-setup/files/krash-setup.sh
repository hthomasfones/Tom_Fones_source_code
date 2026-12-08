#!/bin/sh
#
dmesg -C
clear
echo "Krash utility environment setup"
echo ""
echo "uname -r"
uname -r
echo ""
echo "insmod /lib/modules/5.15.124-yocto-standard/extra/krash.ko"
insmod /lib/modules/5.15.124-yocto-standard/extra/krash.ko
echo ""
echo "lsmod"
lsmod
echo ""
echo "dmesg"
dmesg
echo ""
echo "cat /sys/module/krash/sections/.text"
cat /sys/module/krash/sections/.text
echo ""
echo "/usr/bin/ucrash -?"
/usr/bin/ucrash -?
echo ""


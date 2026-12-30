#!/bin/sh
#/*                                                                            
#/*  PRODUCT      : MAD Device Simulation Framework                            
#/*  COPYRIGHT    : (c) 2027 HTF Consulting                                    
#/*                                                                            
#/* This source code is provided by Dual/GPL license to the Linux open source   
#/* community                                                                  
#/*                                                                             
#/*****************************************************************************
#/*                                                                            
#/*  Module NAME : maddisktest.sh                                                  
##/*                                                                            
#/*  DESCRIPTION : A BASH script for one test of the Mad simulation testware  
#/*                This script insmod(s) the bus-simulation driver and the 
#/*                block dev driver and exercises one or more disks 
#/*                           
#/*                                                                            
#/*  MODULE_AUTHOR("HTF Consulting");                                          
#/*  MODULE_LICENSE("Dual/GPL");                                               
#/*                                                                            
#/* The source code in this file can be freely used, adapted, and redistributed
#/* in source or binary form, so long as an acknowledgment appears in derived  
#/* source files.  The citation should state that the source code comes from a 
#/* set of source files developed by HTF Consulting http://www.htfconsulting.com  
#/*                                               
#/* No warranty is attached.                                                   
#/* HTF Consulting assumes no responsibility for errors or fitness of use      
#/*                                                                            
#/*                                                                            
#/* $Id: maddisktest.sh, v 1.0 2021/01/01 00:00:00 htf $ 
                          
#Set up script environment variables
bdev=1  #we will load and exercise the block-mode device driver
#pcidev=8194 # x2001 block device; legacy int (non-msi)
pcidev=8194 # x2001 block device; legacy int (non-msi)
#
. ./madenv.sh || exit 1
dx=$devnum
allocorder=9
mountpath="/mnt/maddisk$dx"
partpath=$madblockdevpath$dx
delay=3 

#pkill -f 'dmesg -wT'
#dmesg -n 4
pkill -x dmesg
echo N > /sys/module/printk/parameters/ignore_loglevel
dmesg -n 4
clear

printf "\n+++++++++++++++++++++++++++++ MadDiskTest +++++++++++++++++++++++++++++++++++++++++++++++++++ \n"

if mountpoint -q "$mountpath"; then
    umount -v "$mountpath" || exit 2
fi

#Load the simulation & target drivers
#source madinsmods.sh
#. ./madinsmods.sh || exit 3
#insmod "$trgtdrvrpath"madbus.ko "madbus_alloc_order=$allocorder"
insmod "${trgtdrvrpath}madbus.ko" "madbus_alloc_order=${allocorder}"
insmod "$trgtdrvrpath"maddevb.ko
if [ ! -d /sys/module/maddevb ]; then
    echo "ERROR: One or both MAD drivers are not loaded!"
    exit 3
fi
lsmod | grep mad
sleep $delay

ls -l /dev | grep "fd"
#
#cd $appbasepath"/scripts"
#source madrawblk.sh
sleep $delay

cd $appbasepath || exit 4
#
set -x
(set +x ; printf "\nList all floppy disks\n")
ls -l $partpath*
    
if [ ! -b "$partpath" ]; then
    echo "ERROR: Block device $partpath missing!"
    exit 5
fi

(set +x; echo  "===================== dd if=/dev/zero of=$partpath ..." > /dev/kmsg)
dd if=/dev/zero of=$partpath bs=64K count=1 conv=nocreat,fsync || exit 11
sleep $delay

(set +x ; printf "\nList initial parameters of our disk(s)\n")
(set +x; echo  " ==================== lsblk -o ... $partpath" > /dev/kmsg)
lsblk -o NAME,KNAME,PATH,FSSIZE,FSTYPE,FSAVAIL "$partpath"
sleep $delay
#
(set +x; echo  " ==================== fdisk -l $partpath" > /dev/kmsg)
fdisk -l $partpath || exit 12
sleep $delay

disksize=$(blockdev --getsize64 "$partpath")
disksctrs=$(blockdev --getsz "$partpath")
diskkb=$((disksize / 1024))
last_64K_block=$((disksize / 65536 - 1)) ##The last 64KB block in 8MB

(set +x; echo  "mkdir $mountpath")
mkdir -p  $mountpath || exit 13

#delay=1
#Make a file system on our block device
(set +x; echo " ===================== dd if=/dev/zero of=devfd1.img bs=1M count=$diskkb" > /dev/kmsg)
dd if=/dev/zero of=devfd1.img bs=1024 count=$diskkb || exit 21
sleep $delay

(set +x; echo " ===================== mkfs.msdos -F 12 -f 1 --mbr -v -n MADDISK1 devfd1.img" > /dev/kmsg)
mkfs.msdos -F 12 -f 1 --mbr -v -n MADDISK1 devfd1.img || exit 22
sleep $delay

(set +x; echo  " ==================== dd if=devfd1.img of=$partpath bs=4096 count=8" > /dev/kmsg)
dd if=devfd1.img of=$partpath bs=4096 count=8 conv=nocreat,fsync || exit 23
sleep $delay
(set +x; echo " ")
#
#Check the new file system on our block device
(set +x; echo  " ==================== dosfsck -t -V -v $partpath" > /dev/kmsg)
dosfsck -t -V -v $partpath || exit 24
sleep $delay

#Mount the new device to a mount path and verify
(set +x; echo  " ==================== mount -t msdos --source $partpath --target $mountpath" > /dev/kmsg)
mount -t msdos --source "$partpath" --target "$mountpath" || exit 25
mountpoint -q "$mountpath" || exit 26
sleep "$delay"

(set  +x ; echo " ")
(set +x; echo  " ==================== findmnt | grep $partpath" > /dev/kmsg)
findmnt --mountpoint "$mountpath" || exit 27
sleep $delay
 
(set +x; printf "\nList UPDATED parameters of our disk(s)\n")
(set +x; echo  " ==================== lsblk ... $partpath" > /dev/kmsg)
lsblk -o NAME,KNAME,PATH,FSAVAIL,FSSIZE,FSTYPE,FSAVAIL "$partpath" || exit 28
sleep $delay

#Make a new file to show in the directory
datadir=$mountpath"/datafiles/"

(set +x; echo  " ==================== mkdir $datadir" > /dev/kmsg)
mkdir $datadir || exit 31
sleep $delay
cd $datadir || exit 32
pwd
sleep $delay

(set +x; echo  " ==================== cp $scriptpath'grub.cfg'  grub1.cfg" > /dev/kmsg)
cp $scriptpath"grub.cfg"  grub1.cfg
sleep $delay
ls -l
(set +x; echo  " ==================== cat grub1.cfg" > /dev/kmsg)
#cat grub1.cfg
#sleep $delay
set  +x ; echo " " ; set -x

#Exercise the disk through fio
testfile=$datadir"fiotest"
(set +x; echo  " ==================== fallocate -l 128K $testfile ....." > /dev/kmsg)
fallocate -l 128K $testfile || exit 33
sleep $delay
        
#(set +x; echo  " ==================== fio (with verify) --filename=$testfile ....." > /dev/kmsg)        
#fio --filename=$testfile --size=128k --rw=write --bs=8k --iodepth=1 \
#    --numjobs=1 --direct=1 --verify=crc32c --do_verify=1 --verify_fatal=1 \
#    --name=madverify  --eta=always --eta-interval=1
#sleep $delay

(set +x; echo  " ==================== fio --filename=$testfile ....." > /dev/kmsg)
#valgrind --tool=memcheck --track-origins=yes -s --leak-check=full \ 
    fio --filename=$testfile --time_based --runtime=20     \
        --size=128kb --rw=randrw --bsrange=4k-64k          \
        --refill_buffers=1 --buffer_compress_percentage=0  \
        --iodepth=1 --numjobs=1 --direct=1                 \
        --verify=crc32c --do_verify=1 --verify_fatal=1     \
        --name=madverify  --eta=always --eta-interval=1  || exit 34
sleep $delay

#Make another new file to show in the directory
cd $datadir
pwd
(set +x; echo  " ==================== cp $scriptpath'grub.cfg'  grub2.cfg" > /dev/kmsg)
cp $scriptpath"grub.cfg"  grub2.cfg
sleep $delay

(set +x; echo  " ==================== sync $mountpath" > /dev/kmsg)
sync -f $mountpath || exit 35
sleep $delay

ls -l
(set +x; echo  " ==================== cat grub2.cfg" > /dev/kmsg)
#cat grub2.cfg
sleep $delay

(set +x; echo " ==================== sync ..." > /dev/kmsg)
sync
sleep $delay

(set +x; echo " ==================== umount $mountpath" > /dev/kmsg)
cd "$appbasepath" || exit 41
sync
umount $mountpath -v || exit 42
sleep $delay

#Save the disk to a file
cd "$HOME"
savefile="devfd"$dx".sav"
(set +x; echo  " ==================== dd if=$partpath  of=$savefile" > /dev/kmsg)
dd if=$partpath  of=$savefile bs=4096 status=progress ||exit 43
sleep $delay
#
(set +x; echo  " ==================== rmmod(s) ..." > /dev/kmsg)
rmmod $madmodule || exit 44
rmmod $busmodule || exit 45
#pkill -f 'dmesg -wT'
 
lsmod | grep "mad"
sleep $delay

#Dump the device-file in hex
#The MBR and directory should appear at the beginning
#The two copies of grub.cfg should be before and after the random fio data 
clear
printf "\nLets look for an MBR, a directory, data file(s) and binary FIO data\n\n"

(set +x; echo  " ==================== hexdump -C -v $savefile ..." > /dev/kmsg)
hexdump -C -v $savefile | more 

set  +x
printf "\n=== maddisktest.sh fini ===================\n"

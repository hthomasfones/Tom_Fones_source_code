#!/bin/sh
#/*                                                                            
#/*  PRODUCT      : MAD Device Simulation Framework                            
#/*  COPYRIGHT    : (c) 2021 HTF Consulting                                    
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
pcidev=8194 # x2001 block device; legacy int (non-msi)
delay=0.25
dx=1
mountpath="/mnt/maddisk$dx"
madblockdevpath="/dev/fd"
partpath=$madblockdevpath$dx 
grubfile="$PWD/grub.cfg"

pause_fn() {
    set +x 
    read -r -n 1 -s -p "Press Spacebar to continue..."
    echo; echo
    set -x
}
#pause_fn

clear
set -x
printf "\n+++++++++++++++++++++++++++++ MadDiskTest +++++++++++++++++++++++++++++++++++++++++++++++++++ \n"

ls -l /dev | grep "fd"
pause_fn


(set +x ; printf "\nList all floppy disks\n")
ls -l $partpath*
pause_fn

last_64K_block=31   ##The last 64KB block in 2MB
(set +x; echo  "===================== dd if=/dev/zero of=$partpath ..." > /dev/kmsg)
dd if=/dev/zero of=$partpath bs=64K count=1
pause_fn

(set +x ; printf "\nList initial parameters of our disk(s)\n")
(set +x; echo  " ==================== lsblk -o ... $partpath" > /dev/kmsg)
lsblk -o NAME,KNAME,PATH,FSAVAIL,FSSIZE,FSTYPE,FSAVAIL "$partpath"
pause_fn

(set +x; echo  " ==================== fdisk -l $partpath" > /dev/kmsg)
fdisk -l $partpath
pause_fn

(set  +x ; echo " ")
rm -r "$mountpath""/"
#
(set +x; echo  "mkdir $mountpath")
mkdir $mountpath
if [ -f "$mountpath" ];
then
    set +x ; echo " Mount path "$mountpath" exists!" ; set -x
    #exit 9
    pause_fn
fi    

#Make a file system on our block device
(set +x; echo " ===================== dd if=/dev/zero of=devfd1.img bs=1M count=2" > /dev/kmsg)
dd if=/dev/zero of=devfd1.img bs=1M count=2
pause_fn

(set +x; echo " ===================== mkfs.msdos -F 12 -f 1 --mbr -v -n MADDISK1 devfd1.img" > /dev/kmsg)
mkfs.msdos -F 12 -f 1 --mbr -v -n MADDISK1 devfd1.img
pause_fn

(set +x; echo  " ==================== dd if=devfd1.img of=$partpath bs=4096 count=8" > /dev/kmsg)
dd if=devfd1.img of=$partpath bs=4096 count=8
pause_fn
#(set +x; echo " ")
#
#Check the new file system on our block device
(set +x; echo  " ==================== dosfsck -t -V -v $partpath" > /dev/kmsg)
dosfsck -t -V -v $partpath
pause_fn

#Mount the new device to a mount path and verify
(set +x; echo  " ==================== mount -t msdos --source $partpath --target $mountpath" > /dev/kmsg)
mount -t msdos --source $partpath --target $mountpath
pause_fn

(set +x; echo  " ==================== findmnt | grep $partpath" > /dev/kmsg)
findmnt | grep $partpath
pause_fn
 
(set +x; printf "\nList UPDATED parameters of our disk(s)\n")
(set +x; echo  " ==================== lsblk ... $partpath" > /dev/kmsg)
lsblk -o NAME,KNAME,PATH,FSAVAIL,FSSIZE,FSTYPE,FSAVAIL "$partpath"
pause_fn

#Make a new file to show in the directory
datadir=$mountpath"/datafiles"

(set +x; echo  " ==================== mkdir $datadir" > /dev/kmsg)
mkdir $datadir
cd $datadir
pwd
pause_fn

(set +x; echo  " ==================== cp $scriptpath'grub.cfg'  grub1.cfg" > /dev/kmsg)
cp $grubfile grub1.cfg
ls -l
pause_fn

#(set +x; echo  " ==================== cat grub1.cfg" > /dev/kmsg)
#cat grub1.cfg
#set  +x ; echo " " ; set -x

#Exercise the disk through fio
testfile=$datadir"/fiotest"
(set +x; echo  " ==================== fallocate -l 128K $testfile ....." > /dev/kmsg)
fallocate -l 128K $testfile
sleep $delay
(set +x; echo  " ==================== fio --filename=$testfile ....." > /dev/kmsg)

    fio --filename=$testfile \
        --size=32kb --rw=randrw --bs=8k --time_based --runtime=20 \
        --iodepth=1 --numjobs=1 --name=madjob1
pause_fn

#Make another new file to show in the directory
cd $datadir
pwd
(set +x; echo  " ==================== cp $scriptpath'grub.cfg'  grub2.cfg" > /dev/kmsg)
cp $grubfile  grub2.cfg
pause_fn

(set +x; echo  " ==================== sync $mountpath" > /dev/kmsg)
sync -f $mountpath
pause_fn

ls -l
(set +x; echo  " ==================== cat grub2.cfg" > /dev/kmsg)
cat grub2.cfg
pause_fn

#Save the disk to a file
cd ~
savefile="devfd"$dx".sav"
(set +x; echo  " ==================== dd if=$partpath  of=$savefile" > /dev/kmsg)
dd if=$partpath  of=$savefile bs=4096 status=progress

(set +x; echo  " ==================== umount $mountpath" > /dev/kmsg)
umount $mountpath
pause_fn

#(set +x; echo  " ==================== rmmod(s) ..." > /dev/kmsg)
pkill -f 'dmesg -wT'
pause_fn
 
#lsmod | grep "mad"
#pause_fn

#Dump the device-file in hex
#The MBR and directory should appear at the beginning
#The copy of grub.cfg is near the bottom - after the random fio data 
clear
printf "\nLets look for an MBR, a directory, data file(s) and binary FIO data\n\n"
pause_fn

(set +x; echo  " ==================== hexdump -C -v $savefile ..." > /dev/kmsg)
hexdump -C -v $savefile | more 

set  +x
printf "\n=== maddisktest.sh fini ===================\n"

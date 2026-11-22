 Readme file for Madsim -- the Model Abstract Device Simulation package
 December 1, 2026

A. Introduction
   ============
   This software package is intended as a proof of concept of simulating memory-mapped 
   interrupting PCI devices in software on embedded linux. It includes the Yocto-bitbake
   embedded environment meta-files and source code for 1) the pcibus-and device simulating       
   driver, 2) stream and block-mode device drivers, 3) test programs, and 4) bash scripts.     
   All components are built in Yocto-bitbake: project release 5.0 Scarthgap.
   The embedded system is built for the Beagleplay-ai board with Linux 6.12 provided by
   Texas Instruments. 
   
   The simulated hardware device has four registers: interrupt-enable, interrupt-id,
   control and status. It is a very basic device which has two modes...
   buffered sequential io (char-mode) and random access sector-aligned dma io (block-mode).
   The definition of the device can be found in maddefs.h from lines 275 to 475.
   
   There is a Windows version of this simulation on the web site http://www.htfconsulting.com
   This web site provides a visual image of the device and how the test programs and device 
   drivers fit together, as well as a demo of how the windows package works.
   This Linux package does not provide any GUI programs, just command line programs.
   
   Questions and helpful suggestions may be sent to Tom Fones at: tfones@htfconsulting.com.
   
C. Exercising the simulation package
   =================================                               
   If you are working with the VM... please use User-id:htfones, password:Admin123.
   Go to the folder /home/htfones/eclipse-wkspc/madsim/scripts.
   The most useful bash scripts are: maddriverstack.sh, madbufrdiotest.sh, 
   madramdomiotest.sh, maddisktest.sh                                                             	

D. File Manifest
   =============
   madsim/ ... parent folder
     dotconfig.txt 
     The precise xconfig kernel build settings.
     
     page-writeback.c0, page-writeback.c: 
     Before and after source files to document a necessary kernel tweak to 5.7.19.
     
     contiguous.c0, contiguous.c: 
     Before and after source files to document a necessary kernel tweak for working with
     DMA-CMA memory for large allocations 
     
     include/ ... the set of include files for all drivers and test programs
                  source files: madapplib.h, madbusioctls.h, maddefs.h, maddevioctls.h
                                maddrvrdefs.c, maddrvrdefs.h, madkonsts.h, madlib.h
                                sim_aliases.h, simdrvrlib.h
      
     madbus/ ...  parent folder for the pci bus & device simulator
                  source files: madbusmain.c, mbdevthread.c, madbus.h 
                  Module.symvers - export_symbol entry points used to link the device drivers
                  
     maddevb/ ... parent folder for the block-mode device driver
                  source files: maddevbmain.c, maddevbio.c, maddevb_blk_utils.c maddevb.h
                  
     maddevc/ ... parent folder for the char-mode device driver
                  source files: maddevcmain.c, maddevcio.c, maddevc.h
                  
     madsimui/... parent folder for the simulator test program
                  source files: madsimui.cpp, madsimui.h
                  
     madtest/ ... parent folder for both device driver test programs source code
                  source files: madtest.cpp, madtest.h

     madtestb/ ... parent folder for the block-mode driver test programs
                    (not used)

     madtestc/ ... parent folder for the char-mode driver test programs
                   source files: madtestc.cpp
   
     scripts/ ...  a set of bash scripts to drive testing.        
         madenv.sh  ... sets up environment variables
         madinsmods.sh .... loads the device drivers and displays information
                            about drivers and devices
         maddriverstack.sh ... loads and unloads the driver stack   
         madbufrdiotest.sh ... runs the sequential buffered-io test on the 
                               char-mode devices     
         madrandomiotest.sh ... runs the random io test on the char-mode devices     
         madresults.sh ... presents results for the char-device tests
         maddisktest.sh ... runs the test for block-mode devices applying the following:
                            fdisk -l; mkfs; dosfsck; lsblk; mount; fio
         Various other shell scripts which have not been exercised lately.                   
                                                        
                    
E. Important Information
   =====================
   1) As stated above, the test programs are not GUIs, just command line programs.
   
   2) The simulated pci end-point device does not implement any queueing.
      The device driver(s) complete one i/o before initiating the next.

   3) There is now a real-world Model-Abstract-Device.
      Please see the neighboring folder MAd_Hardware_Device.   
      
   4) The extent of the device is limited by how much ram is allocated, using ...
      kmalloc, alloc_pages, or dma_alloc_contiguous (requires a special kernel build ...
      please diff/compare contiguous.c0 and contiguous.c) 
      With 8GB of ram we can kmalloc 2MB (order=9), or alloc_page 4MB (order=10). 
      
   
   Please look to GitHubfor updates.
    https://github.com/hthomasfones/Tom_Fones_source_code/   


/********1*********2*********3*********4*********5**********6*********7*********/
/*                                                                             */
/*  PRODUCT      : MAD Device Simulation Framework                             */
/*  COPYRIGHT    : (c) 2021 HTF Consulting                                     */
/*                                                                             */
/* This source code is provided by Dual/GPL license to the Linux open source   */ 
/* community                                                                   */
/*                                                                             */ 
/*******************************************************************************/
/*                                                                             */
/*  Exe files   : maddevc.ko                                                   */ 
/*                                                                             */
/*  Module NAME : sim_aliases.h                                                */
/*                                                                             */
/*  DESCRIPTION : Properties & Definitions for the MAD character mode driver   */
/*                                                                             */
/*  MODULE_AUTHOR("HTF Consulting");                                           */
/*  MODULE_LICENSE("Dual/GPL");                                                */
/*                                                                             */
/* The source code in this file can be freely used, adapted, and redistributed */
/* in source or binary form, so long as an acknowledgment appears in derived   */
/* source files.  The citation should state that the source code comes from    */
/* a set of source files developed by HTF Consulting                           */
/* http://www.htfconsulting.com                                                */
/*                                                                             */
/* No warranty is attached.                                                    */
/* HTF Consulting assumes no responsibility for errors or fitness of use       */
/*                                                                             */
/*                                                                             */
/* $Id: sim_aliases.h, v 1.0 2021/01/01 00:00:00 htf $                         */
/*                                                                             */
/*******************************************************************************/

//Alias the pci functions to the simulator replacements
//
#undef   pci_register_driver
#define  pci_register_driver    pcisim_register_driver

#undef   pci_unregister_driver
#define  pci_unregister_driver  pcisim_unregister_driver

#undef   pci_get_device 
#define  pci_get_device         pcisim_get_device

#undef   pci_set_drvdata
#undef   pci_get_drvdata
#define  pci_get_drvdata        pcisim_get_drvdata
#define  pci_set_drvdata        pcisim_set_drvdata

#define  pci_read_config_byte   pcisim_read_config_byte
#define  pci_read_config_word   pcisim_read_config_word
#define  pci_read_config_dword  pcisim_read_config_dword

#define  pci_write_config_byte  pcisim_write_config_byte
#define  pci_write_config_word  pcisim_write_config_word
#define  pci_write_config_dword pcisim_write_config_dword

#define  pci_request_region     pcisim_request_region
#define  pci_release_region     pcisim_release_region

#undef   pci_resource_start
#define  pci_resource_start     pcisim_resource_start

#undef   pci_resource_end
#define  pci_resource_end       pcisim_resource_end 

#undef   pci_resource_len
#define  pci_resource_len       pcisim_resource_len

#undef   pci_resource_flags
#define  pci_resource_flags     pcisim_resource_flags
#undef   pci_alloc_irq_vectors
#define  pci_alloc_irq_vectors  pcisim_alloc_irq_vectors
#undef   pci_free_irq_vectors
#define  pci_free_irq_vectors  pcisim_free_irq_vectors
#undef   pci_irq_vector 
#define  pci_irq_vector        pcisim_irq_vector

#define  register_device        sim_register_device
#define  unregister_device      sim_unregister_device
#undef   free_irq 
#define  free_irq              sim_free_irq

//#undef   pci_iomap
//#define  pci_iomap              pcisim_iomap
//#undef   pci_iounmap
//#define  pci_iounmap            pcisim_iounmap

#define  pci_enable_device      pcisim_enable_device
#define  pci_disable_device     pcisim_disable_device
#define  pci_enable_msi_block   pcisim_enable_msi_block
#define  pci_disable_msi        pcisim_disable_msi    

#undef   request_irq 
#define  request_irq            sim_request_irq

#undef   free_irq 
#define  free_irq               sim_free_irq

#undef   dma_set_mask_and_coherent
#define  dma_set_mask_and_coherent  simdma_set_mask_and_coherent

//These functions external to the device driver should be found
//in the bus driver as EXPORT_SYMBOL(x) 
//and should be found in the bus drivers Module.symvers file
extern int    pcisim_register_driver(struct pci_driver *pcidrvr);
extern void   pcisim_unregister_driver(struct pci_driver *pcidrvr);
extern int    sim_register_device(struct device* pDevice, u32 devnum, char* devname);
extern void   sim_unregister_device(struct device* pDevice, u32 devnum);
extern int    pcisim_enable_device(struct pci_dev* pcidev);
extern int    pcisim_disable_device(struct pci_dev* pcidev);
extern void   pcisim_set_drvdata(struct pci_dev* pPciDev, void *drvdata);
extern void*  pcisim_get_drvdata(struct pci_dev* pPciDev);
extern int    pcisim_enable_msi_block(struct pci_dev* pcidev, int num);
extern void   pcisim_disable_msi(struct pci_dev* pPciDev);

//extern void __iomem* 
//pcisim_iomap(struct pci_dev *dev, int bar, unsigned long max);
//extern void pcisim_iounmap(struct pci_dev *dev, void __iomem* pdevaddr);

extern struct pci_dev*
pcisim_get_device(unsigned int vendor, unsigned int device, struct pci_dev *from);

extern void sim_init_sysfs_device(struct device *pDevice, int devnum, 
                                  char* devname, 
                                  struct device_driver *pdriver, void* drvrdata,
                                  void *release_fn);

extern int    pcisim_read_config_byte(const struct pci_dev *dev, int where, U8 *val);
extern int    pcisim_read_config_word(const struct pci_dev *dev, int where, U16 *val);
extern int    pcisim_read_config_dword(const struct pci_dev *dev, int where, uint32_t* val);
extern int    pcisim_request_region(const struct pci_dev *dev, int bar, char* resname);
extern void   pcisim_release_region(const struct pci_dev *dev, int bar);
extern resource_size_t pcisim_resource_start(const struct pci_dev *dev, int bar);
extern resource_size_t pcisim_resource_end(const struct pci_dev *dev, int bar);
extern resource_size_t pcisim_resource_len(const struct pci_dev *dev, int bar);
extern U32    pcisim_resource_flags(const struct pci_dev *dev, int bar);
extern int  __must_check sim_request_irq(unsigned int irq, 
                              /*irqreturn_t (*isrfunxn)()*/ void* isrfunxn,
                              ulong flags, const char* dev_name, void* dev_id);

#if LINUX_VERSION_CODE <= KERNEL_VERSION(5,15,999)
extern int    sim_free_irq(unsigned int irq, void* dev_id);
#endif
#if LINUX_VERSION_CODE >= KERNEL_VERSION(6,6,0)
extern const void *free_irq(unsigned int irq, void *dev_id);
#endif

extern int pcisim_alloc_irq_vectors(struct pci_dev *pdev, unsigned int min_vecs, 
		                            unsigned int max_vecs, unsigned int flags);
extern void pcisim_free_irq_vectors(struct pci_dev *pdev);
extern int pcisim_irq_vector(struct pci_dev *pcidev, unsigned int indx);
extern int simdma_set_mask_and_coherent(struct device *pdev, u64 mask);
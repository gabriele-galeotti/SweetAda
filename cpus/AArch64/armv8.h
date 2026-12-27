
/*
 * armv8.h - ARMv8 architecture definitions.
 *
 * Copyright (C) 2020-2026 Gabriele Galeotti
 *
 * This work is licensed under the terms of the MIT License.
 * Please consult the LICENSE.txt file located in the top-level directory.
 */

#ifndef _ARMV8_H
#define _ARMV8_H 1

#define cpuectlr_el1 s3_1_c15_c2_1

// ACTLR_EL2
#define ACTLR_EL2_CPUECTLR (0x1 << 1)

// ACTLR_EL3
#define ACTLR_EL3_CPUECTLR (0x1 << 1)

// CNTHCTL_EL2
#define CNTHCTL_EL2_EL1PCTEN (0x1 << 0)
#define CNTHCTL_EL2_EL1PCEN  (0x1 << 1)

// CPACR_EL1
#define CPACR_EL1_FPEN_NOTRAP (0x3 << 20)

// CPUECTLR_EL1
#define CPUECTLR_EL1_SMPEN (0x1 << 6)

// HCR_EL2
#define HCR_EL2_RW (0x1 << 31)

// SCTLR_EL1
#define SCTLR_EL1_RESERVED ((0x3 << 28) | (0x3 << 22) | (0x1 << 20) | (0x1 << 11))
#define SCTLR_EL1_M        (0x1 << 0)
#define SCTLR_EL1_C        (0x1 << 2)
#define SCTLR_EL1_I        (0x1 << 12)
#define SCTLR_EL1_WXN      (0x1 << 19)

// SCTLR_EL2
#define SCTLR_EL2_RESERVED ((0x3 << 28) | (0x3 << 22) | (0x1 << 20) | (0x1 << 11))
#define SCTLR_EL2_M        (0x1 << 0)
#define SCTLR_EL2_C        (0x1 << 2)
#define SCTLR_EL2_I        (0x1 << 12)
#define SCTLR_EL2_WXN      (0x1 << 19)

// SCR_EL3
#define SCR_EL3_NS       (0x1 << 0)
#define SCR_EL3_IRQ      (0x1 << 1)
#define SCR_EL3_FIQ      (0x1 << 2)
#define SCR_EL3_EA       (0x1 << 3)
#define SCR_EL3_RESERVED (0x3 << 4)
#define SCR_EL3_SMD      (0x1 << 7)
#define SCR_EL3_HCE      (0x1 << 8)
#define SCR_EL3_SIF      (0x1 << 9)
#define SCR_EL3_RW       (0x1 << 10)

// SPSR_EL2
#define SPSR_EL2_EL1h     (0x5 << 0)
#define SPSR_EL2_EL2h     (0x9 << 0)
#define SPSR_EL2_MASK_ALL (0xF << 6)

// SPSR_EL3
#define SPSR_EL3_EL1h     (0x5 << 0)
#define SPSR_EL3_EL2h     (0x9 << 0)
#define SPSR_EL3_MASK_ALL (0xF << 6)

// TCR_EL1
#define TCR_EL1_T0SZ_2GB         (0x21 << 0)    // The size offset of the memory region addressed by TTBR0_EL1
#define TCR_EL1_IRGN0_NMIWBRAWAC (0x1 << 8)     // Normal memory, Inner Write-Back Read-Allocate Write-Allocate Cacheable
#define TCR_EL1_ORGN0_NMOWBRAWAC (0x1 << 10)    // Normal memory, Outer Write-Back Read-Allocate Write-Allocate Cacheable
#define TCR_EL1_SH0_IS           (0x3 << 12)    // Inner Shareable
#define TCR_EL1_EPD1 (1 << 23)

// TCR_EL2
#define TCR_EL2_T0SZ_2GB         (0x21 << 0)    // The size offset of the memory region addressed by TTBR0_EL2
#define TCR_EL2_IRGN0_NMIWBRAWAC (0x1 << 8)     // Normal memory, Inner Write-Back Read-Allocate Write-Allocate Cacheable
#define TCR_EL2_ORGN0_NMOWBRAWAC (0x1 << 10)    // Normal memory, Outer Write-Back Read-Allocate Write-Allocate Cacheable
#define TCR_EL2_SH0_IS           (0x3 << 12)    // Inner Shareable

// Memory orders
#define DEVICE_nGnRnE               0           // non-Gathering, non-Reordering, no Early write acknowledgement
#define MEMORY_NOWBnTRA__NIWBnTRA__ 0xEE        // Normal memory, Outer Write-Back Non-transient, Outer Read-Allocate policy,                              Normal memory, Inner Write-Back Non-transient, Inner Read-Allocate policy
#define MEMORY_NOWBnTRAWANIWBnTRAWA 0xFF        // Normal memory, Outer Write-Back Non-transient, Outer Read-Allocate policy, Outer Write-Allocate policy, Normal memory, Inner Write-Back Non-transient, Inner Read-Allocate policy, Inner Write-Allocate policy

// MMU
#define MMU_TABLE_DESCRIPTOR (0x3 << 0)         // valid, table
#define MMU_BLOCK_ENTRY      (0x1 << 0)         // valid, block
#define MMU_TABLE_ENTRY      (0x3 << 0)         // valid, table
#define MAIR_INDEX0          0
#define MAIR_INDEX1          8
#define MAIR_INDEX2          16
#define MAIR_INDEX3          24
#define MAIR_INDEX4          32
#define MAIR_INDEX5          40
#define MAIR_INDEX6          48
#define MAIR_INDEX7          56

#endif /* _ARMV8_H */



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

// ACTLR_EL2
#define ACTLR_EL2_CPUECTLR (1 << 1)

// ACTLR_EL3
#define ACTLR_EL3_CPUECTLR (1 << 1)

// CNTHCTL_EL2
#define CNTHCTL_EL2_EL1PCTEN (1 << 0)
#define CNTHCTL_EL2_EL1PCEN  (1 << 1)

// CPACR_EL1
#define CPACR_EL1_FPEN_NOTRAP (0x3 << 20)

// CPUECTLR_EL1
#define CPUECTLR_EL1_SMPEN (1 << 6)

// HCR_EL2
#define HCR_EL2_RW (1 << 31)

// SCTLR_EL1
#define SCTLR_EL1_RESERVED ((0x3 << 28) | (0x3 << 22) | (1 << 20) | (1 << 11))
#define SCTLR_EL1_M        (1 << 0)
#define SCTLR_EL1_C        (1 << 2)
#define SCTLR_EL1_I        (1 << 12)
#define SCTLR_EL1_WXN      (1 << 19)

// SCTLR_EL2
#define SCTLR_EL2_RESERVED ((0x3 << 28) | (0x3 << 22) | (1 << 20) | (1 << 11))
#define SCTLR_EL2_M        (1 << 0)
#define SCTLR_EL2_C        (1 << 2)
#define SCTLR_EL2_I        (1 << 12)
#define SCTLR_EL2_WXN      (1 << 19)

// SCR_EL3
#define SCR_EL3_RESERVED (0x3 << 4)
#define SCR_EL3_NS       (1 << 0)
#define SCR_EL3_RW       (1 << 10)

// SPSR_EL2
#define SPSR_EL2_EL1h     (0x5 << 0)
#define SPSR_EL2_EL2h     (0x9 << 0)
#define SPSR_EL2_MASK_ALL (0x7 << 6)

// SPSR_EL3
#define SPSR_EL3_EL1h     (0x5 << 0)
#define SPSR_EL3_EL2h     (0x9 << 0)
#define SPSR_EL3_MASK_ALL (0x7 << 6)

// TCR_EL1
#define TCR_EL1_EPD1 (1 << 23)

#endif /* _ARMV8_H */


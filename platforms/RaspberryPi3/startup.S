
//
// startup.S - Low-level startup.
//
// Copyright (C) 2020-2026 Gabriele Galeotti
//
// This work is licensed under the terms of the MIT License.
// Please consult the LICENSE.txt file located in the top-level directory.
//

#define __ASSEMBLER__ 1

#include <armv8.h>

////////////////////////////////////////////////////////////////////////////////

                .arch   armv8-a

////////////////////////////////////////////////////////////////////////////////

                .macro EL3_TO_EL2
                ldr     x0,=HCR_EL2_RW
                msr     hcr_el2,x0
                ldr     x0,=(SPSR_EL3_MASK_ALL|SPSR_EL3_EL2h)
                msr     spsr_el3,x0
                adr     x0,1f
                msr     elr_el3,x0
                isb
                eret
1:
                .endm

                .macro EL2_TO_EL1
                ldr     x0,=HCR_EL2_RW
                msr     hcr_el2,x0
                ldr     x0,=(SPSR_EL2_MASK_ALL|SPSR_EL2_EL1h)
                msr     spsr_el2,x0
                adr     x0,1f
                msr     elr_el2,x0
                isb
                eret
1:
                .endm

////////////////////////////////////////////////////////////////////////////////

                .sect   .startup,"ax"

                .type   _start,%function
                .global _start
_start:

                //
                // Disable all DAIF exceptions.
                //
                msr     daifset,#0xF

                //
                // Check if current level = EL3.
                //
                mrs     x0,currentel
                ubfx    x1,x0,2,2
                cmp     x1,3
                beq     1f
                b       .
1:

                //
                // Enable AArch64 & Non-secure on lower exception levels.
                //
                ldr     x0,=(SCR_EL3_RESERVED|SCR_EL3_RW|SCR_EL3_NS)
                msr     scr_el3,x0

                //
                // CPACR_EL1/FPEN Advanced SIMD and floating-point registers.
                //
                mrs     x1,cpacr_el1
                orr     x0,x1,#CPACR_EL1_FPEN_NOTRAP
                msr     cpacr_el1,x0

                //
                // Enable CPUECTLR_EL1.
                // The CPUECTLR_EL1 is write accessible in EL1 if
                // - ACTLR_EL3.CPUECTLR is 1, and
                // - ACTLR_EL2.CPUECTLR is 1,
                // or
                // - ACTLR_EL3.CPUECTLR is 1 and SCR.NS is 0.
                //
                mrs     x1,actlr_el3
                orr     x0,x1,#ACTLR_EL3_CPUECTLR
                msr     actlr_el3,x0
                mrs     x1,actlr_el2
                orr     x0,x1,#ACTLR_EL2_CPUECTLR
                msr     actlr_el2,x0

                //
                // Enable CPUECTLR_EL1.SMPEN.
                //
                mrs     x1,cpuectlr_el1
                orr     x0,x1,#CPUECTLR_EL1_SMPEN
                msr     cpuectlr_el1,x0

                //
                // Enable EL1 access to physical/virtual timers.
                //
                mrs     x0,cnthctl_el2
                orr     x0,x0,#(CNTHCTL_EL2_EL1PCEN|CNTHCTL_EL2_EL1PCTEN)
                msr     cnthctl_el2,x0
                msr     cntvoff_el2,xzr

                isb

                EL3_TO_EL2

                //
                // MMU setup (EL2).
                //
                .extern mmu_l1
                .extern mmu_l2
                .extern mmu_l2_2
                tlbi    alle2
                dsb     ish
                isb
                movz    x0,#(DEVICE_nGnRnE<<MAIR_INDEX1|MEMORY_NOWBnTRAWANIWBnTRAWA<<MAIR_INDEX0)
                msr     mair_el2,x0
                ldr     x0,=(TCR_EL2_SH0_IS|TCR_EL2_ORGN0_NMOWBRAWAC|TCR_EL2_IRGN0_NMIWBRAWAC|TCR_EL2_T0SZ_2GB)
                msr     tcr_el2,x0
                adrp    x0,mmu_l1
                adrp    x1,mmu_l2
                orr     x1,x1,#MMU_TABLE_DESCRIPTOR
                str     x1,[x0]
                msr     ttbr0_el2,x0

                //
                // Enable MMU & cache (EL2).
                //
                mrs     x0,sctlr_el2
                bic     x0,x0,#SCTLR_EL2_WXN
                movz    x1,#(SCTLR_EL2_I|SCTLR_EL2_C|SCTLR_EL2_M)
                orr     x0,x0,x1
                msr     sctlr_el2,x0

                isb

                //
                // Allow only master core to execute code.
                //
                mrs     x0,mpidr_el1
                and     x0,x0,#0xFF
                cbnz    x0,core_is_ap

                //
                // Initialize .bss section.
                //
                .extern _sbss
                .extern _ebss
                ldr     x1,=_sbss
                ldr     x2,=_ebss
                mov     w0,#0
                b       2f
1:              str     w0,[x1],#4
2:              cmp     x1,x2
                blt     1b

                //
                // Setup stack pointer.
                //
                ldr     x0,=kernel_stack
                mov     sp,x0
                mov     fp,sp

                //
                // Jump to high-level code.
                //
                .extern _ada_main
                bl      _ada_main

dead:           b       .

core_is_ap:
                // x0 contains core #
                .extern ap_key
                .extern ap_sp
                .extern ap_pc
                ldr     x1,=ap_key
                ldr     w2,=0xAA55AA55
1:              ldr     w3,[x1],#0
                cmp     w2,w3
                bne     1b
                ldr     x1,=ap_sp
                ldr     x2,=ap_pc
                lsl     x0,x0,#3
                add     x1,x1,x0
                add     x2,x2,x0
1:              ldr     x13,[x1],#0
                ldr     x3,[x2],#0
                cbz     x13,1b
                cbz     x3,1b
                mov     sp,x13
                br      x3

                .size   _start,.-_start

////////////////////////////////////////////////////////////////////////////////

                .sect   .data

////////////////////////////////////////////////////////////////////////////////

                .sect   .bss

                .align  8
                .space  4096
kernel_stack:


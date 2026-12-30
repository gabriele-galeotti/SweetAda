
//
// startup.S - Low-level startup.
//
// Copyright (C) 2020-2026 Gabriele Galeotti
//
// This work is licensed under the terms of the MIT License.
// Please consult the LICENSE.txt file located in the top-level directory.
//

#define __ASSEMBLER__ 1

#include <armv7a.h>
#include <configure.h>

////////////////////////////////////////////////////////////////////////////////

                .syntax unified

                .sect   .startup,"ax"

                .type   _start,%function
                .global _start
_start:

                //
                // Clear IRQ & FIQ.
                //
                cpsid   if

                //
                // Read MPIDR and select core #0.
                //
                mrc     p15,0,r0,c0,c0,5
                mov     r1,#MPIDR_BIT31
                tst     r0,r1
                beq     1f
                // system is MPCore
                mov     r1,#MPIDR_U
                tst     r0,r1
                bne     1f
                // # of cores > 1
                and     r0,r0,#0x1
                cmp     r0,#0
                bne     core_is_ap
1:

                //
                // CPU is in supervisor mode.
                // CPSR defaults to IRQ&FIRQ disabled.
                // CPU modes setup: enter each mode one at the time, setting
                // stack and IRQ/FIRQ flags.
                //
                mrs     r0,cpsr
                bic     r0,r0,#Mode_MASK
                orr     r1,r0,#Mode_FIQ
                msr     cpsr,r1
                ldr     sp,=FIQ_stack
                orr     r1,r0,#Mode_IRQ
                msr     cpsr,r1
                ldr     sp,=IRQ_stack
                orr     r1,r0,#Mode_ABT
                msr     cpsr,r1
                ldr     sp,=ABT_stack
                orr     r1,r0,#Mode_UND
                msr     cpsr,r1
                ldr     sp,=UND_stack
                orr     r1,r0,#Mode_SVC
                msr     cpsr,r1
                ldr     sp,=SVC_stack

                //
                // Initialize .bss section.
                //
                .extern _sbss
                .extern _ebss
                ldr     r1,=_sbss
                ldr     r2,=_ebss
                mov     r0,#0
                b       2f
1:              str     r0,[r1],#4
2:              cmp     r1,r2
                blt     1b

                //
                // Jump to high-level code.
                //
                .extern _ada_main
                bl      _ada_main

dead:           b       .

                .size   _start,.-_start

core_is_ap:
                // r0 contains core #
                sub     r1,r0,#1
hold:           wfe
                ldr     r0,=ap_sp
                ldr     sp,[r0,r1,lsl #2]
                cmp     sp,#0
                beq     hold
                ldr     r0,=ap_pc
                ldr     lr,[r0,r1,lsl #2]
                cmp     lr,#0
                beq     hold
                bx      lr

////////////////////////////////////////////////////////////////////////////////
// movdata                                                                    //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////

movdata:
                // registers used: r0-r3
                .extern _etext
                .extern _sdata
                .extern _edata
                ldr     r1,=_etext
                ldr     r2,=_sdata
                ldr     r3,=_edata
                b       2f
1:              ldr     r0,[r1],#4
                str     r0,[r2],#4
2:              cmp     r2,r3
                blt     1b
                mov     pc,lr

////////////////////////////////////////////////////////////////////////////////

                .sect   .data

                .balign 4

                .global ap_pc
ap_pc:          .rept   NCORES-1
                .long   0
                .endr
                .global ap_sp
ap_sp:          .rept   NCORES-1
                .long   0
                .endr

////////////////////////////////////////////////////////////////////////////////

                .sect   .bss

                .align  8
                .space  1024
IRQ_stack:
                .align  8
                .space  1024
FIQ_stack:
                .align  8
                .space  1024
UND_stack:
                .align  8
                .space  1024
ABT_stack:
                .align  8
                .space  2048
SVC_stack:
                .align  8
                .space  4096
USR_stack:


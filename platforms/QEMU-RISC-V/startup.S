
//
// startup.S - Low-level startup.
//
// Copyright (C) 2020-2026 Gabriele Galeotti
//
// This work is licensed under the terms of the MIT License.
// Please consult the LICENSE.txt file located in the top-level directory.
//

#define __ASSEMBLER__ 1

#include <riscv.h>
#include <configure.h>

////////////////////////////////////////////////////////////////////////////////

                .option arch,+zicsr,+zifencei

                .sect   .text,"ax"

                .type   _start,@function
                .global _start
_start:

                //
                // Set mstatus[MPP] = M.
                //
                li      t0,mstatus_MPP_M
                csrw    mstatus,t0
                la      t0,1f
                csrw    mepc,t0
                mret
1:

                //
                // Clear medeleg/mideleg.
                //
                csrw    medeleg,zero
                csrw    mideleg,zero

                //
                // Boot the selected hart.
                //
                li      t1,BOOT_HART
                csrr    t0,mhartid
                beq     t0,t1,1f
                j       hart_is_ap
1:

                //
                // Setup stack pointer.
                //
                la      sp,kernel_stack

                //
                // Initialize .bss section.
                //
                .extern _sbss
                .extern _ebss
                la      t0,_sbss
                la      t1,_ebss
                ble     t1,t0,2f
1:              SAVEREG zero,(t0)
                addi    t0,t0,__SIZEOF_POINTER__
                blt     t0,t1,1b
2:

                //
                // Jump to high-level code.
                //
                .extern _ada_main
                jal     _ada_main

dead:           j       .

hart_is_ap:
                // t0 contains hart #
                addi    t0,t0,-1
                la      t1,ap_sp
                la      t2,ap_pc
                slli    t0,t0,XLEN_ORDER
                add     t1,t1,t0
                add     t2,t2,t0
1:              LOADREG sp,(t1)
                LOADREG t3,(t2)
                beqz    sp,1b
                beqz    t3,1b
                jalr    (t3)

                .size   _start,.-_start

////////////////////////////////////////////////////////////////////////////////

                .sect   .data

                .balign 8

                .global ap_pc
ap_pc:          .rept   NHARTS-1
#if   __riscv_xlen == 32
                .long   0
#elif __riscv_xlen == 64
                .quad   0
#endif
                .endr

                .global ap_sp
ap_sp:          .rept   NHARTS-1
#if   __riscv_xlen == 32
                .long   0
#elif __riscv_xlen == 64
                .quad   0
#endif
                .endr

////////////////////////////////////////////////////////////////////////////////

                .sect   .bss

                .p2align 4
                .space  4096
kernel_stack:


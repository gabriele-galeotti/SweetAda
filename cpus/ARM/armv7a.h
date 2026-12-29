
/*
 * armv7a.h - ARM architecture definitions.
 *
 * Copyright (C) 2020-2026 Gabriele Galeotti
 *
 * This work is licensed under the terms of the MIT License.
 * Please consult the LICENSE.txt file located in the top-level directory.
 */

#ifndef _ARMv7A_H
#define _ARMv7A_H 1

#define Mode_USR  0x10
#define Mode_FIQ  0x11
#define Mode_IRQ  0x12
#define Mode_SVC  0x13
#define Mode_MON  0x16
#define Mode_ABT  0x17
#define Mode_HYP  0x1A
#define Mode_UND  0x1B
#define Mode_SYS  0x1F
#define Mode_MASK 0x1F

#define MPIDR_U     (1 << 30)
#define MPIDR_BIT31 (1 << 31)

#endif /* _ARMv7A_H */


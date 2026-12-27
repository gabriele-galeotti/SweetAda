
//
// mmu.S - ARMv8A memory mapping.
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

#define MAIR_INDEX(x)    ((x)<<2)
#define NS               (0x1<<5)
#define AP_EL123RW_EL0NA 0
#define AP_EL123RW_EL0RW (0x1<<6)
#define AP_EL123RO_EL0NA (0x2<<6)
#define AP_EL123RO_EL0RO (0x3<<6)
#define SH_NONE          0
#define SH_UNPREDICTABLE (0x1<<8)
#define SH_OUTER         (0x2<<8)
#define SH_INNER         (0x3<<8)
#define AF_NONE          0
#define AF_USED          (0x1<<10)
#define OUTADDR(x)       ((x)&0x0000FFFFFFFFF000)
#define PXN              (0x1<<53)
#define UXN              (0x1<<54)

#define MEMORY    0 // normal memory -> MAIR index 0
#define MEMORY_NC 1 // no-cached memory -> MAIR index 1
#define DEVICE    1 // device -> MAIR index 1

                .macro MMUENTRY startaddr endaddr size index uxn
                .dword \
                       (\uxn)              | \
                       OUTADDR(\startaddr) | \
                       AF_USED             | \
                       SH_OUTER            | \
                       AP_EL123RW_EL0NA    | \
                       NS                  | \
                       MAIR_INDEX(\index)  | \
                       MMU_BLOCK_ENTRY
                .ifge \endaddr-(\startaddr+\size)
                MMUENTRY (\startaddr+\size),\endaddr,\size,\index,\uxn
                .endif
                .endm

////////////////////////////////////////////////////////////////////////////////

                .sect   .data

                .p2align 12
                .global mmu_l2
mmu_l2:

                //
                // RAM 0x00000000-0x3ABFFFFF
                //
                MMUENTRY 0x00000000,0x00FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x01000000,0x01FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x02000000,0x02FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x03000000,0x03FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x04000000,0x04FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x05000000,0x05FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x06000000,0x06FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x07000000,0x07FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x08000000,0x08FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x09000000,0x09FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x0A000000,0x0AFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x0B000000,0x0BFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x0C000000,0x0CFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x0D000000,0x0DFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x0E000000,0x0EFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x0F000000,0x0FFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x10000000,0x10FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x11000000,0x11FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x12000000,0x12FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x13000000,0x13FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x14000000,0x14FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x15000000,0x15FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x16000000,0x16FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x17000000,0x17FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x18000000,0x18FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x19000000,0x19FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x1A000000,0x1AFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x1B000000,0x1BFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x1C000000,0x1CFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x1D000000,0x1DFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x1E000000,0x1EFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x1F000000,0x1FFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x20000000,0x20FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x21000000,0x21FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x22000000,0x22FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x23000000,0x23FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x24000000,0x24FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x25000000,0x25FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x26000000,0x26FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x27000000,0x27FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x28000000,0x28FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x29000000,0x29FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x2A000000,0x2AFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x2B000000,0x2BFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x2C000000,0x2CFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x2D000000,0x2DFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x2E000000,0x2EFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x2F000000,0x2FFFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x30000000,0x30FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x31000000,0x31FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x32000000,0x32FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x33000000,0x33FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x34000000,0x34FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x35000000,0x35FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x36000000,0x36FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x37000000,0x37FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x38000000,0x38FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x39000000,0x39FFFFFF,0x200000,MEMORY,0
                MMUENTRY 0x3A000000,0x3ABFFFFF,0x200000,MEMORY,0

                //
                // RAM uncached 0x3AC00000-0x3ADFFFFF
                // this special chunk of memory is a temporary area used for
                // uncached data to be shared by different threads (see the
                // M_Data variables in application.adb)
                //
                MMUENTRY 0x3AC00000,0x3ADFFFFF,0x200000,MEMORY_NC,UXN

                //
                // UC 0x3AE00000-0x3AFFFFFF
                //
                MMUENTRY 0x3AE00000,0x3AFFFFFF,0x200000,MEMORY_NC,UXN

                //
                // VideoCore 0x3B000000-0x3B1FFFFF
                //
                MMUENTRY 0x3B000000,0x3B1FFFFF,0x200000,MEMORY_NC,UXN

                //
                // VC 0x3B200000-0x3EFFFFFF
                //
                MMUENTRY 0x3B200000,0x3BFFFFFF,0x200000,MEMORY_NC,UXN
                MMUENTRY 0x3C000000,0x3CFFFFFF,0x200000,MEMORY_NC,UXN
                MMUENTRY 0x3D000000,0x3DFFFFFF,0x200000,MEMORY_NC,UXN
                MMUENTRY 0x3E000000,0x3EFFFFFF,0x200000,MEMORY_NC,UXN

                //
                // I/O 0x3F000000-0x3FFFFFFF
                //
                MMUENTRY 0x3F000000,0x3FFFFFFF,0x200000,DEVICE,UXN

                .p2align 12
                .global mmu_l2_2
mmu_l2_2:
                .rept   512
                .dword  0
                .endr

                //
                // Translation table base.
                //
                .p2align 12
                .global mmu_l1
mmu_l1:
                .dword  0


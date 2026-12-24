
#
# Master Makefile
#
# Copyright (C) 2020-2026 Gabriele Galeotti
#
# This work is licensed under the terms of the MIT License.
# Please consult the LICENSE.txt file located in the top-level directory.
#

#
# Arguments:
# make arguments
#
# Environment variables:
# VERBOSE
# OS
# NULL
# PLATFORM
# SUBPLATFORM
# CPU
# CPU_MODEL
# RTS
# TOOLCHAIN_NAME
# NOBUILD
# PROBEVARIABLE
# PROBEVARIABLES
#

################################################################################
#                                                                              #
# Setup initialization.                                                        #
#                                                                              #
################################################################################

.POSIX:

MAKEFILE_MASTER_INCLUDED := Y

# obtain invocation informations
MAKEFILENAME := $(lastword $(MAKEFILE_LIST))
MAKEFILEDIR  := $(abspath $(dir $(MAKEFILENAME)))

# default goal
.DEFAULT_GOAL := help

# default kernel basename
KERNEL_BASENAME := kernel

# initialize configuration dependencies
CONFIGURE_DEPS :=

# verbose mode, "Y"/"y"/"1" = enabled
VERBOSE ?=
override VERBOSE := $(subst y,Y,$(subst 1,y,$(VERBOSE)))
export VERBOSE

# deterministic build
.NOTPARALLEL:

################################################################################
#                                                                              #
# Partitioning and check of Makefile goals.                                    #
#                                                                              #
################################################################################

#
# List of recognized goals:
#
# C  = cleaning goal
# I  = info goal
# L  = libutils goal
# NP = not-platform goal
# P  = platform goal
# R  = RTS goal
# S  = service goal
# V  = probe variable(s) goal
#
# libutils-elftool      L       S       NP
# libutils-exe-wrapper  L       S       NP
# infodump              I               NP
# probevariable         V               NP
# probevariables        V               NP
# clean                 C               NP
# distclean             C               NP
# configure-save                S       NP
# configure-restore             S       NP
# createkernelcfg               S       NP
# help                          S       NP
# tools-check                   S       NP
# rts                   R               NP
# prebuild                              P
# configure                             P
# $(KERNEL_BASENAME)                    P
# all                                   P
# kernel-info                           P
# kernel-libinfo                        P
# postbuild                             P
# session-start                         P
# session-end                           P
# run                                   P
# debug                                 P
#

# libutils goals
LIBUTILS_GOALS := libutils-elftool     \
                  libutils-exe-wrapper

# info goals
INFO_GOALS := infodump

# probe variables(s) goals
PROBEVARIABLE_GOALS := probevariable  \
                       probevariables

# information detection goals
INFOCONFIG_GOALS := $(INFO_GOALS)          \
                    $(PROBEVARIABLE_GOALS) \
                    configure

# clean/distclean goals
CLEANING_GOALS := clean     \
                  distclean

# general service goals
SERVICE_GOALS := configure-save    \
                 configure-restore \
                 createkernelcfg   \
                 help              \
                 tools-check       \
                 $(LIBUTILS_GOALS)

# not-platform-related goals
NOT_PLATFORM_GOALS := $(SERVICE_GOALS)       \
                      $(INFO_GOALS)          \
                      $(PROBEVARIABLE_GOALS) \
                      $(CLEANING_GOALS)      \
                      rts

# platform-related goals
PLATFORM_GOALS := prebuild           \
                  configure          \
                  $(KERNEL_BASENAME) \
                  all                \
                  kernel-info        \
                  kernel-libinfo     \
                  postbuild          \
                  session-start      \
                  session-end        \
                  run                \
                  debug

# all goals
ALL_GOALS := $(NOT_PLATFORM_GOALS) \
             $(PLATFORM_GOALS)

# check Makefile target
NOT_MAKEFILE_GOALS := $(filter-out $(ALL_GOALS),$(MAKECMDGOALS))
ifneq ($(NOT_MAKEFILE_GOALS),)
$(error Error: $(NOT_MAKEFILE_GOALS): no known Makefile target, try "make help")
endif

# probevariable[s] must be issued as single target
ifneq ($(filter probevariable probevariables,$(MAKECMDGOALS)),)
ifneq ($(words $(MAKECMDGOALS)),1)
$(error Error: no multiple targets can be specified)
endif
endif

# add silent operation in non-verbose mode, except when building utilities
ifneq ($(VERBOSE),Y)
ifeq ($(filter $(MAKECMDGOALS),$(LIBUTILS_GOALS)),)
MAKEFLAGS += s
endif
MAKEFLAGS += --no-print-directory
endif

################################################################################
#                                                                              #
# Setup directories and utilities.                                             #
#                                                                              #
################################################################################

# generate SWEETADA_PATH
SWEETADA_PATH ?= $(MAKEFILEDIR)
export SWEETADA_PATH

# LIBUTILS_DIRECTORY is special because it is an integral part of the build
# system, it shall be immediately visible in order to use utilities
LIBUTILS_DIRECTORY := libutils
export LIBUTILS_DIRECTORY

# include operating system setup
include Makefile.os.in
CONFIGURE_DEPS += Makefile.os.in

# load complex functions
include Makefile.fn.in
CONFIGURE_DEPS += Makefile.fn.in

# add LIBUTILS_DIRECTORY to PATH
ifeq ($(OSTYPE),cmd)
PATH := $(subst /,\,$(SWEETADA_PATH))\$(LIBUTILS_DIRECTORY);$(PATH)
else
PATH := $(SWEETADA_PATH)/$(LIBUTILS_DIRECTORY):$(PATH)
endif
export PATH

# load build system utilities
include Makefile.ut.in
CONFIGURE_DEPS += Makefile.ut.in

################################################################################
#                                                                              #
# Setup finalization.                                                          #
#                                                                              #
################################################################################

# build flag and version control
DOTSWEETADA := .sweetada

# default kernel filenames
KERNEL_CFGFILE := $(KERNEL_BASENAME).cfg
KERNEL_DEPFILE := $(KERNEL_BASENAME).d
KERNEL_OBJFILE := $(KERNEL_BASENAME).obj
KERNEL_OUTFILE := $(KERNEL_BASENAME).o
KERNEL_ROMFILE := $(KERNEL_BASENAME).rom

# GNAT target dependent information
GNATTDI_FILENAME := gnat.tdi

# GNAT .adc filename
GNATADC_FILENAME := gnat.adc

# GPRbuild project
KERNEL_GPRFILE := sweetada.gpr

# GPRbuild configuration
CONFIGUREGPR_FILENAME := configure.gpr

# initialize GPRbuild dependencies
GPRBUILD_DEPS :=

# cleaning
CLEAN_OBJECTS_COMMON     := *.a *.aout *.bin *.d *.dwo *.elf *.hex *.log *.lst  \
                            *.o *.out* *.srec *.td *.tmp $(KERNEL_BASENAME).map
DISTCLEAN_OBJECTS_COMMON := $(GNATTDI_FILENAME)      \
                            $(GNATADC_FILENAME)      \
                            $(CONFIGUREGPR_FILENAME)

# check for RTS build
ifeq ($(MAKECMDGOALS),rts)
# before setting of a default RTS and loading configuration.in (which defines
# the RTS type used by the platform), save RTS variable from the environment
# in order to correctly build the RTS specified when issuing the "rts" target
RTS_BUILD := $(RTS)
endif

# read the master configuration file
include configuration.in
CONFIGURE_DEPS += configuration.in

# default system parameters
BUILD_MODE         ?= GNATMAKE
ADA_MODE           ?= ADA22
STACK_LIMIT        ?= 4096
LD_SCRIPT          ?= linker.lds
KERNEL_ENTRY_POINT ?= _start

# OS_WINDOWS_SYMLINK shall be defined for platform Makefiles
ifneq ($(filter cmd msys,$(OSTYPE)),)
ifeq ($(OS_WINDOWS_SYMLINK),)
OS_WINDOWS_SYMLINK := HARD
endif
endif

# check for a configured toolchain
ifneq ($(filter rts $(PLATFORM_GOALS),$(MAKECMDGOALS)),)
ifeq ($(TOOLCHAIN_PREFIX),)
$(error Error: no valid TOOLCHAIN_PREFIX)
endif
endif

# add TOOLCHAIN_PREFIX to PATH
ifneq ($(TOOLCHAIN_PREFIX),)
ifeq      ($(OSTYPE),cmd)
PATH := $(TOOLCHAIN_PREFIX)\bin;$(PATH)
else ifeq ($(OSTYPE),msys)
TOOLCHAIN_PREFIX_MSYS := $(shell cygpath.exe -u "$(TOOLCHAIN_PREFIX)" 2> /dev/null)
PATH := $(TOOLCHAIN_PREFIX_MSYS)/bin:$(PATH)
else
PATH := $(TOOLCHAIN_PREFIX)/bin:$(PATH)
endif
endif

# add GPRBUILD_PREFIX to PATH
ifeq ($(BUILD_MODE),GPRbuild)
ifneq ($(GPRBUILD_PREFIX),)
ifeq      ($(OSTYPE),cmd)
PATH := $(GPRBUILD_PREFIX)\bin;$(PATH)
else ifeq ($(OSTYPE),msys)
GPRBUILD_PREFIX_MSYS := $(shell cygpath.exe -u "$(GPRBUILD_PREFIX)" 2> /dev/null)
PATH := $(GPRBUILD_PREFIX_MSYS)/bin:$(PATH)
else
PATH := $(GPRBUILD_PREFIX)/bin:$(PATH)
endif
endif
endif

# re-export PATH so that we can use everything
export PATH

# make these useful variables publicly available
ifeq ($(OSTYPE),cmd)
PROGRAM_FILES := $(shell ECHO %ProgramFiles%)
export PROGRAM_FILES
PROGRAM_FILES_x86 := $(shell ECHO %ProgramFiles(x86)%)
export PROGRAM_FILES_x86
endif

################################################################################
#                                                                              #
# Physical geometry of the build system.                                       #
#                                                                              #
################################################################################

# hierarchies
PLATFORM_BASE_DIRECTORY := platforms
CPU_BASE_DIRECTORY      := cpus
APPLICATION_DIRECTORY   := application
CLIBRARY_DIRECTORY      := clibrary
CORE_DIRECTORY          := core
DRIVERS_DIRECTORY       := drivers
MODULES_DIRECTORY       := modules
OBJECT_DIRECTORY        := obj
LIBRARY_DIRECTORY       := lib
RTS_DIRECTORY           := rts
SHARE_DIRECTORY         := share

KERNEL_PARENT_PATH     := $(call parent-path,)
KERNEL_PARENT_PATH_OBJ := $(call parent-path,$(OBJECT_DIRECTORY))
KERNEL_PARENT_PATH_RTS := $(call parent-path,$(RTS_DIRECTORY))

# PLATFORMs - CPUs - RTSes
ifeq ($(OSTYPE),cmd)
PLATFORMS := $(shell $(CHDIR) $(PLATFORM_BASE_DIRECTORY) && $(call ls-dirs) 2>nul)
CPUS      := $(shell $(CHDIR) $(CPU_BASE_DIRECTORY) && $(call ls-dirs) 2>nul)
RTSES     := $(shell                                                 \
               SET "VERBOSE="                                     && \
               SET "PATH=$(PATH)"                                 && \
               SET "KERNEL_PARENT_PATH=$(KERNEL_PARENT_PATH_RTS)" && \
               "$(MAKE)"                                             \
                 --debug=n                                           \
                 --no-print-directory                                \
                 -C $(RTS_DIRECTORY)                                 \
                 PROBEVARIABLE=RTSES                                 \
                 probevariable                                       \
               2>nul)
else
PLATFORMS := $(shell ($(CHDIR) $(PLATFORM_BASE_DIRECTORY) && $(call ls-dirs)) 2> /dev/null)
CPUS      := $(shell ($(CHDIR) $(CPU_BASE_DIRECTORY) && $(call ls-dirs)) 2> /dev/null)
RTSES     := $(shell                                          \
               VERBOSE=                                       \
               PATH="$(PATH)"                                 \
               KERNEL_PARENT_PATH="$(KERNEL_PARENT_PATH_RTS)" \
               "$(MAKE)"                                      \
                 --debug=n                                    \
                 --no-print-directory                         \
                 -C $(RTS_DIRECTORY)                          \
                 PROBEVARIABLE=RTSES                          \
                 probevariable                                \
               2> /dev/null)
endif

################################################################################
#                                                                              #
# Initialize variables.                                                        #
#                                                                              #
################################################################################

#
# TOOLCHAIN_NAME: initialized from configuration.
# TOOLCHAIN_PROGRAM_PREFIX: synthesized from TOOLCHAIN_NAME.
# GCC_VERSION: is the GCC version string; if empty, the toolchain is believed
# to be non-existent.
# LIBGCC_FILENAME: is the filename of the "multilib" LibGCC determined by
# compiler configuration switches.
# RTS_PATH: is the specific path of a well-defined "multilib" RTS (e.g., the
# multilib subdirectory used by the build system), determined by compiler
# configuration switches.
# PLATFORM_DIRECTORY: directory of the configured platform
# CPU_DIRECTORY: directory of the configured CPU
# CPU_MODEL_DIRECTORY: additional directory of the configured CPU
#
TOOLCHAIN_NAME           :=
TOOLCHAIN_PROGRAM_PREFIX :=
GCC_VERSION              :=
LIBGCC_FILENAME          :=
RTS_PATH                 :=
PLATFORM_DIRECTORY       :=
CPU_DIRECTORY            :=
CPU_MODEL_DIRECTORY      :=

#
# Initialize toolchain default switches.
#
AS_SWITCHES_DEFAULT       :=
ADAC_SWITCHES_DEFAULT     :=
CPP_SWITCHES_DEFAULT      :=
CC_SWITCHES_DEFAULT       :=
CXXC_SWITCHES_DEFAULT     :=
GNATPREP_SWITCHES_DEFAULT :=
GNATMAKE_SWITCHES_DEFAULT :=
GNATBIND_SWITCHES_DEFAULT :=
GNATLINK_SWITCHES_DEFAULT :=
GNATLS_SWITCHES_DEFAULT   :=
GPRBUILD_SWITCHES_DEFAULT :=
AR_SWITCHES_DEFAULT       :=
LD_SWITCHES_DEFAULT       :=
NM_SWITCHES_DEFAULT       :=
OBJCOPY_SWITCHES_DEFAULT  :=
OBJDUMP_SWITCHES_DEFAULT  :=
RANLIB_SWITCHES_DEFAULT   :=
READELF_SWITCHES_DEFAULT  :=
SIZE_SWITCHES_DEFAULT     :=
STRIP_SWITCHES_DEFAULT    :=

#
# Initialize warning/style toolchain switches.
#
AS_SWITCHES_WARNING   :=
ADAC_SWITCHES_WARNING :=
ADAC_SWITCHES_STYLE   :=
CPP_SWITCHES_WARNING  :=
CC_SWITCHES_WARNING   :=
CXXC_SWITCHES_WARNING :=


#
# Initialize cpu-dependent toolchain switches.
#
GCC_SWITCHES_CPU :=
LD_SWITCHES_CPU  :=

#
# Initialize platform-dependent toolchain switches.
#
AS_SWITCHES_PLATFORM           :=
GCC_SWITCHES_PLATFORM          :=
LOWLEVEL_FILES_PLATFORM        :=
GCC_SWITCHES_LOWLEVEL_PLATFORM :=
LD_SWITCHES_PLATFORM           :=
OBJCOPY_SWITCHES_PLATFORM      :=
OBJDUMP_SWITCHES_PLATFORM      :=
SIZE_SWITCHES_PLATFORM         :=

#
# Initialize RTS-imported switches.
#
ADAC_SWITCHES_RTS         :=
CC_SWITCHES_RTS           :=
LIBGNAT                   :=
LIBGNARL                  :=
SUPPRESS_STANDARD_LIBRARY :=

#
# Initialize include directories and implicit units.
#
INCLUDE_DIRECTORIES       :=
CPU_INCLUDE_DIRECTORIES   :=
EXTRA_INCLUDE_DIRECTORIES :=
IMPLICIT_CORE_UNITS       :=
IMPLICIT_CLIBRARY_UNITS   :=

#
# Support variables & parameters.
#
GPR_CORE_CPU            :=
GCCDEFINES_CPU          :=
GNATMAKE_FILEMAPPING    :=
GNATBIND_SECONDARYSTACK :=
USE_TESTAPPLICATION     :=
ENABLE_SPLIT_DWARF      :=

#
# Platform configuration files.
#
CONFIGURE_FILES_PLATFORM :=

#
# Ada source files to be preprocessed.
#
GNATPREP_FILES :=

#
# User-specific command.
#
PREBUILD_COMMAND  ?=
POSTBUILD_COMMAND ?=

################################################################################
#                                                                              #
# Global PLATFORM/CPU configuration logic.                                     #
#                                                                              #
################################################################################

ifneq ($(MAKECMDGOALS),)
ifeq ($(filter distclean,$(MAKECMDGOALS)),distclean)
override undefine PLATFORM
override undefine SUBPLATFORM
override undefine CPU
override undefine CPU_MODEL
endif
ifneq ($(filter createkernelcfg,$(MAKECMDGOALS)),createkernelcfg)
-include $(KERNEL_CFGFILE)
endif
ifeq ($(SUBPLATFORM),)
override SUBPLATFORM := .
endif
# PLATFORM processing
ifneq ($(filter $(sort      \
        $(CLEANING_GOALS)   \
        $(INFOCONFIG_GOALS) \
        configure-save      \
        rts                 \
        $(PLATFORM_GOALS)), \
        $(MAKECMDGOALS)),)
ifneq ($(PLATFORM),)
# PLATFORM defined
ifeq ($(filter $(PLATFORM),$(PLATFORMS)),)
$(error Error: no valid PLATFORM)
endif
PLATFORM_DIRECTORY    := $(PLATFORM_BASE_DIRECTORY)/$(PLATFORM)
PLATFORM_SUBDIRECTORY := $(PLATFORM_BASE_DIRECTORY)/$(PLATFORM)/$(SUBPLATFORM)
ifeq ($(OSTYPE),cmd)
PLATFORM_DIRECTORY_CMD    := $(PLATFORM_BASE_DIRECTORY)\$(PLATFORM)
PLATFORM_SUBDIRECTORY_CMD := $(PLATFORM_BASE_DIRECTORY)\$(PLATFORM)\$(SUBPLATFORM)
endif
ifeq ($(filter distclean,$(MAKECMDGOALS)),distclean)
-include $(PLATFORM_SUBDIRECTORY)/configuration.in
else
include $(PLATFORM_SUBDIRECTORY)/configuration.in
endif
CONFIGURE_DEPS += $(PLATFORM_SUBDIRECTORY)/configuration.in
endif
endif
# CPU processing
ifneq ($(CPU),)
# CPU defined
ifeq ($(filter $(CPU),$(CPUS)),)
$(error Error: no valid CPU)
endif
ifneq ($(filter $(sort       \
         $(CLEANING_GOALS)   \
         $(INFOCONFIG_GOALS) \
         configure-save      \
         rts                 \
         $(PLATFORM_GOALS)), \
         $(MAKECMDGOALS)),)
CPU_DIRECTORY := $(CPU_BASE_DIRECTORY)/$(CPU)
include $(CPU_DIRECTORY)/configuration.in
ifeq ($(TOOLCHAIN_NAME),)
$(warning *** Warning: no valid TOOLCHAIN_NAME.)
endif
CONFIGURE_DEPS += $(CPU_DIRECTORY)/configuration.in
endif
else
# CPU must be known for the RTS goal
ifeq ($(filter rts,$(MAKECMDGOALS)),rts)
$(error Error: no valid CPU)
endif
endif
endif
ifneq ($(filter configure-save configure-restore,$(MAKECMDGOALS)),)
include configuration.user.in
endif

# toolchain specifications
include Makefile.tc.in
CONFIGURE_DEPS += Makefile.tc.in

################################################################################
#                                                                              #
# Standard components configuration.                                           #
#                                                                              #
################################################################################

ifneq ($(filter-out         \
         createkernelcfg    \
         configure-restore, \
         $(MAKECMDGOALS)),)
include $(APPLICATION_DIRECTORY)/configuration.in
CONFIGURE_DEPS += $(APPLICATION_DIRECTORY)/configuration.in
ifeq ($(USE_CLIBRARY),Y)
include $(CLIBRARY_DIRECTORY)/configuration.in
CONFIGURE_DEPS += $(CLIBRARY_DIRECTORY)/configuration.in
endif
include $(CORE_DIRECTORY)/configuration.in
CONFIGURE_DEPS += $(CORE_DIRECTORY)/configuration.in
include $(DRIVERS_DIRECTORY)/configuration.in
CONFIGURE_DEPS += $(DRIVERS_DIRECTORY)/configuration.in
include $(MODULES_DIRECTORY)/configuration.in
CONFIGURE_DEPS += $(MODULES_DIRECTORY)/configuration.in
endif

################################################################################
#                                                                              #
# Post-configuration finalization.                                             #
#                                                                              #
################################################################################

#
# Now that the complete configuration is known, do a finalization on some
# sensible parameters.
#

ifneq ($(filter $(PLATFORM_GOALS),$(MAKECMDGOALS)),)
ifeq ($(filter GNATMAKE GPRbuild,$(BUILD_MODE)),)
$(warning *** Warning: no valid BUILD_MODE.)
endif
endif

# if RTS_BUILD is null, use the one read from configuration files
ifeq ($(RTS_BUILD),)
RTS_BUILD := $(RTS)
endif

# high-precedence include directories
ifneq ($(PLATFORM),)
ifneq ($(CPU),)
# head-insert CPU directory
INCLUDE_DIRECTORIES := $(CPU_DIRECTORY) $(INCLUDE_DIRECTORIES)
# head-insert optional directories
ifneq ($(CPU_INCLUDE_DIRECTORIES),)
INCLUDE_DIRECTORIES := $(CPU_INCLUDE_DIRECTORIES) $(INCLUDE_DIRECTORIES)
endif
# head-insert CPU_MODEL directory
ifneq ($(CPU_MODEL_DIRECTORY),)
INCLUDE_DIRECTORIES := $(CPU_MODEL_DIRECTORY) $(INCLUDE_DIRECTORIES)
endif
endif
# head-insert PLATFORM (and SUBPLATFORM) directory
INCLUDE_DIRECTORIES := $(PLATFORM_DIRECTORY) $(INCLUDE_DIRECTORIES)
ifneq ($(SUBPLATFORM),.)
INCLUDE_DIRECTORIES := $(PLATFORM_SUBDIRECTORY) $(INCLUDE_DIRECTORIES)
endif
endif
# head-insert EXTRA_INCLUDE_DIRECTORIES
ifneq ($(EXTRA_INCLUDE_DIRECTORIES),)
INCLUDE_DIRECTORIES := $(EXTRA_INCLUDE_DIRECTORIES) $(INCLUDE_DIRECTORIES)
endif

# import implicit units
IMPLICIT_ALI_UNITS += $(IMPLICIT_CORE_UNITS)     \
                      $(IMPLICIT_CLIBRARY_UNITS)

# fragment included by all library sub-makefiles
CONFIGURE_DEPS += Makefile.lb.in

# GPRbuild configuration dependencies
ifeq ($(BUILD_MODE),GPRbuild)
ifneq ($(filter $(PLATFORM_GOALS) $(INFOCONFIG_GOALS),$(MAKECMDGOALS)),)
ifeq ($(OSTYPE),cmd)
GPRBUILD_DEPS += $(sort $(shell $(GPRDEPS) $(KERNEL_GPRFILE) 2>nul))
else
GPRBUILD_DEPS += $(sort $(shell $(GPRDEPS) $(KERNEL_GPRFILE) 2> /dev/null))
endif
endif
endif

################################################################################
#                                                                              #
# Compilation debugging.                                                       #
#                                                                              #
################################################################################

-include Makefile.db.in

################################################################################
#                                                                              #
# Export variables to environment and sub-makefiles.                           #
#                                                                              #
################################################################################

# beautify some variables
INCLUDE_DIRECTORIES     := $(filter-out ,$(INCLUDE_DIRECTORIES))
IMPLICIT_CORE_UNITS     := $(filter-out ,$(IMPLICIT_CORE_UNITS))
ifeq ($(USE_CLIBRARY),Y)
IMPLICIT_CLIBRARY_UNITS := $(filter-out ,$(IMPLICIT_CLIBRARY_UNITS))
endif
IMPLICIT_ALI_UNITS      := $(filter-out ,$(IMPLICIT_ALI_UNITS))
ifeq ($(BUILD_MODE),GPRbuild)
GPR_CORE_CPU            := $(filter-out ,$(GPR_CORE_CPU))
endif

# build system
export                           \
       MAKE                      \
       KERNEL_BASENAME           \
       KERNEL_CFGFILE            \
       KERNEL_DEPFILE            \
       KERNEL_OUTFILE            \
       KERNEL_ROMFILE            \
       PLATFORM_BASE_DIRECTORY   \
       PLATFORM_DIRECTORY        \
       PLATFORM_SUBDIRECTORY     \
       PLATFORM_DIRECTORY_CMD    \
       PLATFORM_SUBDIRECTORY_CMD \
       CPUS                      \
       CPU_BASE_DIRECTORY        \
       CPU_DIRECTORY             \
       CPU_MODEL_DIRECTORY       \
       APPLICATION_DIRECTORY     \
       CLIBRARY_DIRECTORY        \
       CORE_DIRECTORY            \
       DRIVERS_DIRECTORY         \
       MODULES_DIRECTORY         \
       LIBRARY_DIRECTORY         \
       OBJECT_DIRECTORY          \
       RTSES                     \
       RTS_DIRECTORY             \
       SHARE_DIRECTORY           \
       GNATTDI_FILENAME          \
       GNATADC_FILENAME          \
       CONFIGUREGPR_FILENAME     \
       INCLUDE_DIRECTORIES       \
       IMPLICIT_CORE_UNITS       \
       IMPLICIT_CLIBRARY_UNITS   \
       IMPLICIT_ALI_UNITS        \
       CLEAN_OBJECTS_COMMON      \
       DISTCLEAN_OBJECTS_COMMON  \
       CONFIGURE_DEPS

# toolchain
export                           \
       TOOLCHAIN_PREFIX          \
       GPRBUILD_PREFIX           \
       TOOLCHAIN_NAME_AArch64    \
       TOOLCHAIN_NAME_ARM        \
       TOOLCHAIN_NAME_AVR        \
       TOOLCHAIN_NAME_M68k       \
       TOOLCHAIN_NAME_MIPS       \
       TOOLCHAIN_NAME_MIPS64     \
       TOOLCHAIN_NAME_MicroBlaze \
       TOOLCHAIN_NAME_NiosII     \
       TOOLCHAIN_NAME_OpenRISC   \
       TOOLCHAIN_NAME_PowerPC    \
       TOOLCHAIN_NAME_RISCV      \
       TOOLCHAIN_NAME_SPARC      \
       TOOLCHAIN_NAME_SPARC64    \
       TOOLCHAIN_NAME_SuperH     \
       TOOLCHAIN_NAME_SH4        \
       TOOLCHAIN_NAME_System390  \
       TOOLCHAIN_NAME_x86        \
       TOOLCHAIN_NAME_x86_64     \
       TOOLCHAIN_NAME            \
       TOOLCHAIN_PROGRAM_PREFIX  \
       TOOLCHAIN_GCC             \
       TOOLCHAIN_ADAC            \
       TOOLCHAIN_AR              \
       TOOLCHAIN_AS              \
       TOOLCHAIN_CC              \
       TOOLCHAIN_GDB             \
       TOOLCHAIN_LD              \
       TOOLCHAIN_NM              \
       TOOLCHAIN_OBJDUMP         \
       TOOLCHAIN_RANLIB          \
       GCC_VERSION               \
       RTS_PATH                  \
       ADAC                      \
       ADAC_GNATBIND             \
       ADAC_SWITCHES_WARNING     \
       ADAC_SWITCHES_STYLE       \
       AR                        \
       AS                        \
       CC                        \
       CPP                       \
       GDB                       \
       GNATBIND                  \
       GNATCHOP                  \
       GNATLINK                  \
       GNATLS                    \
       GNATMAKE                  \
       GNATMAKE_DEPEND           \
       GNATPREP                  \
       GNATXREF                  \
       GPRBUILD                  \
       GPRCLEAN                  \
       LD                        \
       NM                        \
       OBJCOPY                   \
       OBJDUMP                   \
       RANLIB                    \
       READELF                   \
       SIZE                      \
       STRIP

# configuration
export                                \
       PLATFORM                       \
       SUBPLATFORM                    \
       CPU                            \
       CPU_MODEL                      \
       FPU_MODEL                      \
       GPR_CORE_CPU                   \
       GCCDEFINES_CPU                 \
       BUILD_MODE                     \
       ELABORATION_MODEL              \
       OPTIMIZATION_LEVEL             \
       SUPPRESS_ALL_CHECKS            \
       RTS                            \
       PROFILE                        \
       ADA_MODE                       \
       SUPPRESS_STANDARD_LIBRARY      \
       USE_LIBGCC                     \
       USE_LIBM                       \
       USE_CLIBRARY                   \
       CONFIGURE_FILES_PLATFORM       \
       ADAC_SWITCHES_RTS              \
       CC_SWITCHES_RTS                \
       GCC_SWITCHES_CPU               \
       GCC_SWITCHES_PLATFORM          \
       LOWLEVEL_FILES_PLATFORM        \
       GCC_SWITCHES_LOWLEVEL_PLATFORM \
       LD_SCRIPT                      \
       LD_SWITCHES_CPU                \
       EXTERNAL_OBJECTS               \
       EXTERNAL_ALIS                  \
       STACK_LIMIT                    \
       GNATBIND_SECONDARYSTACK        \
       USE_TESTAPPLICATION            \
       KERNEL_ENTRY_POINT             \
       PREBUILD_COMMAND               \
       POSTBUILD_COMMAND              \
       OS_WINDOWS_SYMLINK

ifneq ($(PYTHON),)
export PYTHON
endif

ifneq ($(TCLSH),)
export TCLSH
endif

ifeq ($(BUILD_MODE),GNATMAKE)
export USE_EXE_WRAPPER
endif

export USE_ELFTOOL
ifeq ($(USE_ELFTOOL),Y)
export ELFTOOL
endif

################################################################################
#                                                                              #
# Private non-global definitions and variables.                                #
#                                                                              #
################################################################################

MAKE_APPLICATION_ARGS := SHELL="$(SHELL)"                                                \
                         KERNEL_PARENT_PATH=$(call parent-path,$(APPLICATION_DIRECTORY)) \
                         -C $(APPLICATION_DIRECTORY)
MAKE_CLIBRARY_ARGS    := SHELL="$(SHELL)"                                             \
                         KERNEL_PARENT_PATH=$(call parent-path,$(CLIBRARY_DIRECTORY)) \
                         -C $(CLIBRARY_DIRECTORY)
MAKE_CORE_ARGS        := SHELL="$(SHELL)"                                         \
                         KERNEL_PARENT_PATH=$(call parent-path,$(CORE_DIRECTORY)) \
                         -C $(CORE_DIRECTORY)
MAKE_CPU_ARGS         := SHELL="$(SHELL)"                                                    \
                         KERNEL_PARENT_PATH=$(call parent-path,$(CPU_BASE_DIRECTORY)/$(CPU)) \
                         -C $(CPU_BASE_DIRECTORY)/$(CPU)
MAKE_DRIVERS_ARGS     := SHELL="$(SHELL)"                                            \
                         KERNEL_PARENT_PATH=$(call parent-path,$(DRIVERS_DIRECTORY)) \
                         -C $(DRIVERS_DIRECTORY)
MAKE_MODULES_ARGS     := SHELL="$(SHELL)"                                            \
                         KERNEL_PARENT_PATH=$(call parent-path,$(MODULES_DIRECTORY)) \
                         -C $(MODULES_DIRECTORY)
MAKE_PLATFORM_ARGS    := SHELL="$(SHELL)"                                                              \
                         KERNEL_PARENT_PATH=$(call parent-path,$(PLATFORM_BASE_DIRECTORY)/$(PLATFORM)) \
                         -C $(PLATFORM_BASE_DIRECTORY)/$(PLATFORM)
MAKE_RTS_ARGS         := SHELL="$(SHELL)"                                        \
                         KERNEL_PARENT_PATH=$(call parent-path,$(RTS_DIRECTORY)) \
                         -C $(RTS_DIRECTORY)

CLEAN_OBJECTS     := $(KERNEL_OBJFILE)       \
                     $(KERNEL_OUTFILE)       \
                     $(KERNEL_ROMFILE)       \
                     $(CLEAN_OBJECTS_COMMON)

DISTCLEAN_OBJECTS := $(KERNEL_CFGFILE)           \
                     $(DISTCLEAN_OBJECTS_COMMON)
ifeq ($(OSTYPE),cmd)
DISTCLEAN_OBJECTS += $(CORE_DIRECTORY)\linker.ad*
DISTCLEAN_OBJECTS += $(subst /,\,$(GNATPREP_FILES))
else
DISTCLEAN_OBJECTS += $(CORE_DIRECTORY)/linker.ad*
DISTCLEAN_OBJECTS += $(GNATPREP_FILES)
endif

################################################################################
#                                                                              #
# Library selection.                                                           #
#                                                                              #
################################################################################

ifeq ($(USE_LIBGCC),Y)
LIBGCC_OBJECT := "$(LIBGCC_FILENAME)"
else
LIBGCC_OBJECT :=
endif

ifeq ($(USE_LIBM),Y)
LIBM_OBJECT := "$(LIBM_FILENAME)"
else
LIBM_OBJECT :=
endif

LIBGNAT_OBJECT  := $(RTS_DIRECTORY)/$(LIBGNAT)
LIBGNARL_OBJECT := $(RTS_DIRECTORY)/$(LIBGNARL)

ifeq ($(USE_CLIBRARY),Y)
CLIBRARY_OBJECT := $(OBJECT_DIRECTORY)/libclibrary.a
else
CLIBRARY_OBJECT :=
endif

################################################################################
#                                                                              #
# Targets.                                                                     #
#                                                                              #
################################################################################

#
# Default target.
#

.PHONY: help
help:
	@$(call echo-print,"make help (default)")
	@$(call echo-print,"  Display an help about Make targets.")
	@$(call echo-print,"make [RTS=<rts>] [CPU=<cpu>] [CPU_MODEL=<cpu_model>] \
                                 [TOOLCHAIN_NAME=<toolchain_name>] rts")
	@$(call echo-print,"  Build RTS <rts> for CPU <cpu> [CPU model <cpu_model>] \
                              using toolchain <toolchain_name>.")
	@$(call echo-print,"make PLATFORM=<platform> [SUBPLATFORM=<subplatform>] createkernelcfg")
	@$(call echo-print,"  Create the '$(KERNEL_CFGFILE)' main configuration file.")
	@$(call echo-print,"make configure")
	@$(call echo-print,"  Create configuration/support files for this platform.")
	@$(call echo-print,"make all")
	@$(call echo-print,"  Perform the same as 'make $(KERNEL_BASENAME)'.")
	@$(call echo-print,"make $(KERNEL_BASENAME)")
	@$(call echo-print,"  Build the kernel target-output file '$(KERNEL_OUTFILE)'.")
	@$(call echo-print,"make prebuild")
	@$(call echo-print,"  Perform platform-specific initializations.")
	@$(call echo-print,"make postbuild")
	@$(call echo-print,"  Perform platform-specific finalizations \
                              and build a customized binary file '$(KERNEL_ROMFILE)'.")
	@$(call echo-print,"make session-start")
	@$(call echo-print,"  Perform session start activities.")
	@$(call echo-print,"make session-end activities")
	@$(call echo-print,"  Perform session end activities.")
	@$(call echo-print,"make run")
	@$(call echo-print,"  Run the kernel.")
	@$(call echo-print,"make debug")
	@$(call echo-print,"  Run the kernel with debugger active.")
	@$(call echo-print,"make infodump")
	@$(call echo-print,"  Dump essential informations.")
	@$(call echo-print,"make kernel-libinfo")
	@$(call echo-print,"  Generate library informations.")
	@$(call echo-print,"make kernel-info")
	@$(call echo-print,"  Generate kernel informations.")
	@$(call echo-print,"make clean")
	@$(call echo-print,"  Clean object files.")
	@$(call echo-print,"make distclean")
	@$(call echo-print,"  Clean object files and all configuration/support files.")
	@$(call echo-print,"make tools-check")
	@$(call echo-print,"  Check whether Makefile tools are available.")
	@$(call echo-print,"make libutils-elftool")
	@$(call echo-print,"  Build ELFtool.")
	@$(call echo-print,"make libutils-exe-wrapper")
	@$(call echo-print,"  Build EXE-wrapper.")
	@$(call echo-print,"make configure-save")
	@$(call echo-print,"  Load and execute a user-owned 'configuration.user.in' file \
                              to save configuration files.")
	@$(call echo-print,"make configure-restore")
	@$(call echo-print,"  Load and execute a user-owned 'configuration.user.in' file \
                              to restore configuration files.")
	@$(call echo-print,"make PROBEVARIABLE=<variablename> probevariable")
	@$(call echo-print,"  Obtain the value of a variable.")
	@$(call echo-print,"make PROBEVARIABLES=<variablename_list> probevariables")
	@$(call echo-print,"  Generate a list of assignments to define variables \
                              (each assignment ends with a '|').")
	@$(call echo-print,"")
	@$(call echo-print,"Available CPUs: $(CPUS)")
	@$(call echo-print,"")
	@$(call echo-print,"Available RTSes: $(RTSES)")
	@$(call echo-print,"")
	@$(call echo-print,"Available Platforms: $(PLATFORMS)")
	@$(call echo-print,"")
ifneq ($(PLATFORM),)
ifneq ($(SUBPLATFORM),.)
	@$(call echo-print,"Current PLATFORM/SUBPLATFORM: $(PLATFORM)/$(SUBPLATFORM)")
else
	@$(call echo-print,"Current PLATFORM: $(PLATFORM)")
endif
	@$(call echo-print,"")
endif

#
# Ada source files to be preprocessed.
#

%.ads: %.adsp
	$(call brief-command, \
        $(GNATPREP)                                                 \
                    $< $@                                           \
                    $(GNATPREP_DEFINES_$(notdir $(subst .ads,,$@))) \
        ,[GNATPREP],$@)
%.adb: %.adbp
	$(call brief-command, \
        $(GNATPREP)                                                 \
                    $< $@                                           \
                    $(GNATPREP_DEFINES_$(notdir $(subst .adb,,$@))) \
        ,[GNATPREP],$@)

#
# EXE-wrapper management.
#

ifeq ($(USE_EXE_WRAPPER),Y)
EXE_WRAPPER_TIMESTAMP_FILENAME := $(OBJECT_DIRECTORY)/exe_wrapper.tmp
ifeq      ($(BUILD_MODE),GNATMAKE)
GNATMAKE_WRAPPER := "--GCC=$(EXE_WRAPPER)"                                               \
                    "-DEXE_WRAPPER_EXECUTABLE=$(firstword $(ADAC))"                      \
                    "-DEXE_WRAPPER_TIMESTAMP_FILENAME=$(EXE_WRAPPER_TIMESTAMP_FILENAME)" \
                    "-DEXE_WRAPPER_VERBOSE=$(VERBOSE)"                                   \
                    "-DEXE_WRAPPER_BRIEFTEXT=$(shell $(call brief-text,[EXE-WRAP],(+)))"
else ifeq ($(BUILD_MODE),GPRbuild)
GPRBUILD_WRAPPER := "-XUSE_EXE_WRAPPER=$(USE_EXE_WRAPPER)"                               \
                    "-XEXE_WRAPPER_EXECUTABLE=$(EXE_WRAPPER)"                            \
                    "-XEXE_WRAPPER_TIMESTAMP_FILENAME=$(EXE_WRAPPER_TIMESTAMP_FILENAME)" \
                    "-XEXE_WRAPPER_VERBOSE=$(VERBOSE)"                                   \
                    "-XEXE_WRAPPER_BRIEFTEXT="
endif
else
ifeq      ($(BUILD_MODE),GNATMAKE)
GNATMAKE_WRAPPER :=
else ifeq ($(BUILD_MODE),GPRbuild)
GPRBUILD_WRAPPER :=
endif
endif

#
# Compile phase.
#

.PHONY: FORCE
FORCE:

$(OBJECT_DIRECTORY)/libplatform.a: FORCE
	$(MAKE) $(MAKE_PLATFORM_ARGS) all

$(OBJECT_DIRECTORY)/libcpu.a: FORCE
	$(MAKE) $(MAKE_CPU_ARGS) all

$(OBJECT_DIRECTORY)/libcore.a: FORCE
	$(MAKE) $(MAKE_CORE_ARGS) all

$(CLIBRARY_OBJECT): FORCE
ifeq ($(USE_CLIBRARY),Y)
	$(MAKE) $(MAKE_CLIBRARY_ARGS) all
endif

ifeq ($(USE_EXE_WRAPPER),Y)
$(EXE_WRAPPER_TIMESTAMP_FILENAME): FORCE
else
.PHONY: compile-main
compile-main:
endif
ifeq      ($(BUILD_MODE),GNATMAKE)
	@$(REM) GNATMAKE-driven procedure
	$(call brief-command, \
        $(GNATMAKE)                                      \
                    $(GNATMAKE_WRAPPER)                  \
                    $(GNATMAKE_FILEMAPPING)              \
                    --RTS="$(RTS_DIRECTORY)/$(RTS_PATH)" \
                    -gnatec=$(GNATADC_FILENAME)          \
                    -D $(OBJECT_DIRECTORY)               \
                    $(foreach                            \
                      d,$(INCLUDE_DIRECTORIES),          \
                      -I$(d)                             \
                      )                                  \
                    -c                                   \
                    main.adb                             \
        ,[GNATMAKE],main.adb)
else ifeq ($(BUILD_MODE),GPRbuild)
	@$(REM) GPRbuild-driven procedure
	$(call brief-command, \
        $(GPRBUILD)                                            \
                    $(GPRBUILD_WRAPPER)                        \
                    -c -p                                      \
                    -P $(KERNEL_GPRFILE)                       \
                    -XKERNEL_PARENT_PATH=$(KERNEL_PARENT_PATH) \
        ,[GPRBUILD-C],$(KERNEL_GPRFILE))
endif

#
# Bind phase.
#

B__MAIN_ADB_DEPS :=
B__MAIN_ADB_DEPS += $(OBJECT_DIRECTORY)/libplatform.a
B__MAIN_ADB_DEPS += $(OBJECT_DIRECTORY)/libcpu.a
B__MAIN_ADB_DEPS += $(OBJECT_DIRECTORY)/libcore.a
B__MAIN_ADB_DEPS += $(CLIBRARY_OBJECT)
ifeq ($(USE_EXE_WRAPPER),Y)
B__MAIN_ADB_DEPS += $(EXE_WRAPPER_TIMESTAMP_FILENAME)
else
B__MAIN_ADB_DEPS += compile-main
endif
$(OBJECT_DIRECTORY)/b__main.adb: $(B__MAIN_ADB_DEPS)
	@$(REM) bind all units and generate b__main
ifeq ($(USE_EXE_WRAPPER),Y)
ifeq ($(OSTYPE),cmd)
	IF NOT EXIST $(EXE_WRAPPER_TIMESTAMP_FILENAME)               \
          $(call create-emptyfile,$(EXE_WRAPPER_TIMESTAMP_FILENAME))
else
	if [ ! -e $(EXE_WRAPPER_TIMESTAMP_FILENAME) ] ; then           \
          $(call create-emptyfile,$(EXE_WRAPPER_TIMESTAMP_FILENAME)) ; \
        fi
endif
endif
ifeq      ($(BUILD_MODE),GNATMAKE)
	$(call brief-command, \
        $(GNATBIND)                                      \
                    -o b__main.adb                       \
                    -F -e -l -n -s                       \
                    --RTS="$(RTS_DIRECTORY)/$(RTS_PATH)" \
                    -A=gnatbind_alis.lst                 \
                    -O=gnatbind_objs.lst                 \
                    $(foreach                            \
                      d,$(INCLUDE_DIRECTORIES),          \
                      -I$(d)                             \
                      )                                  \
                    $(patsubst                           \
                      %,$(OBJECT_DIRECTORY)/%.ali,       \
                      main $(IMPLICIT_ALI_UNITS)         \
                      )                                  \
                    $(EXTERNAL_ALIS)                     \
                    > gnatbind_elab.lst                  \
        ,[GNATBIND],b__main.adb)
ifeq ($(OSTYPE),cmd)
	$(MV) b__main.ad* $(OBJECT_DIRECTORY)\ $(NULL)
else
	$(MV) b__main.ad* $(OBJECT_DIRECTORY)/
endif
else ifeq ($(BUILD_MODE),GPRbuild)
ifeq ($(OSTYPE),cmd)
	$(RM) $(OBJECT_DIRECTORY)\main.bexch
	$(call brief-command, \
        (                                                       \
         $(GPRBUILD)                                            \
                     -b                                         \
                     -P $(KERNEL_GPRFILE)                       \
                     -XKERNEL_PARENT_PATH=$(KERNEL_PARENT_PATH) \
         || (ECHO __exitstatus__=1)                             \
        ) | $(GPRBINDFILT) gnatbind_elab.lst                    \
        ,[GPRBUILD-B],$(KERNEL_GPRFILE))
	$(MV) $(OBJECT_DIRECTORY)\gnatbind_objs.lst .\ 2>nul
else
	$(RM) $(OBJECT_DIRECTORY)/main.bexch
	$(call brief-command, \
        (                                                       \
         $(GPRBUILD)                                            \
                     -b                                         \
                     -P $(KERNEL_GPRFILE)                       \
                     -XKERNEL_PARENT_PATH=$(KERNEL_PARENT_PATH) \
         || printf "%s\n" "__exitstatus__=$$?"                  \
        ) | $(GPRBINDFILT) gnatbind_elab.lst                    \
        ,[GPRBUILD-B],$(KERNEL_GPRFILE))
	$(MV) $(OBJECT_DIRECTORY)/gnatbind_objs.lst ./ 2> /dev/null
endif
endif
ifeq ($(OSTYPE),msys)
	$(PROCESSALIS)                                                              \
                       -r "$(shell cygpath.exe -m "$(SWEETADA_PATH)" 2> /dev/null)" \
                       gnatbind_alis.lst
	$(PROCESSOBJS)                                                              \
                       -b $(BUILD_MODE)                                             \
                       -o $(OBJECT_DIRECTORY)                                       \
                       -r "$(shell cygpath.exe -m "$(SWEETADA_PATH)" 2> /dev/null)" \
                       $(foreach u,$(IMPLICIT_ALI_UNITS),-i $(u).o)                 \
                       gnatbind_objs.lst
else
	$(PROCESSALIS)                       \
                       -r "$(SWEETADA_PATH)" \
                       gnatbind_alis.lst
	$(PROCESSOBJS)                                              \
                       -b $(BUILD_MODE)                             \
                       -o $(OBJECT_DIRECTORY)                       \
                       -r "$(SWEETADA_PATH)"                        \
                       $(foreach u,$(IMPLICIT_ALI_UNITS),-i $(u).o) \
                       gnatbind_objs.lst
endif

#
# Compile the binder-generated source file.
#

B__MAIN_O_DEPS :=
B__MAIN_O_DEPS += $(OBJECT_DIRECTORY)/b__main.adb
$(OBJECT_DIRECTORY)/b__main.o: $(B__MAIN_O_DEPS)
	@$(REM) compile the main program, incorporating the given elaboration order
ifeq ($(BUILD_MODE),GNATMAKE)
	$(call brief-command, \
        $(CHDIR) $(OBJECT_DIRECTORY)                                                    && \
        $(ADAC_GNATBIND)                                                                   \
                         -o b__main.o                                                      \
                         --RTS="$(KERNEL_PARENT_PATH_OBJ)/$(RTS_DIRECTORY)/$(RTS_PATH)"    \
                         -c                                                                \
                         b__main.adb                                                       \
        ,[ADAC],b__main.adb)
endif

#
# Linker script management.
#

$(PLATFORM_SUBDIRECTORY)/$(LD_SCRIPT): FORCE
	$(MAKE) $(MAKE_PLATFORM_ARGS) linker-script

$(CORE_DIRECTORY)/linker.ads  \
$(CORE_DIRECTORY)/linker.adb: $(CONFIGURE_DEPS) $(PLATFORM_SUBDIRECTORY)/$(LD_SCRIPT)
	$(LINKERADSB)                                       \
                      $(PLATFORM_SUBDIRECTORY)/$(LD_SCRIPT) \
                      $(CORE_DIRECTORY)/linker

#
# Link phase.
#

.PHONY: b__main-update
b__main-update:
ifeq ($(OSTYPE),cmd)
	$(RM) $(OBJECT_DIRECTORY)\b__main.adb
else
	$(RM) $(OBJECT_DIRECTORY)/b__main.adb
endif

ifeq ($(NOBUILD),Y)
$(KERNEL_OUTFILE):
else
KERNEL_OUTFILE_DEPS :=
KERNEL_OUTFILE_DEPS += $(DOTSWEETADA)
KERNEL_OUTFILE_DEPS += $(GNATPREP_FILES)
KERNEL_OUTFILE_DEPS += $(CORE_DIRECTORY)/linker.ads
KERNEL_OUTFILE_DEPS += $(CORE_DIRECTORY)/linker.adb
ifeq ($(BUILD_MODE),GPRbuild)
ifeq ($(wildcard $(OBJECT_DIRECTORY)/b__main.o),)
KERNEL_OUTFILE_DEPS += b__main-update
endif
endif
KERNEL_OUTFILE_DEPS += $(OBJECT_DIRECTORY)/b__main.o
$(KERNEL_OUTFILE): $(KERNEL_OUTFILE_DEPS)
endif
	@$(REM) link phase
	$(call brief-command, \
        $(LD)                                          \
              -o $@                                    \
              -T $(PLATFORM_SUBDIRECTORY)/$(LD_SCRIPT) \
              --start-group                            \
              @gnatbind_objs.lst                       \
              $(OBJECT_DIRECTORY)/b__main.o            \
              $(EXTERNAL_OBJECTS)                      \
              $(LIBM_OBJECT)                           \
              $(CLIBRARY_OBJECT)                       \
              $(OBJECT_DIRECTORY)/libcore.a            \
              $(LIBGNARL_OBJECT) $(LIBGNAT_OBJECT)     \
              $(OBJECT_DIRECTORY)/libcpu.a             \
              $(OBJECT_DIRECTORY)/libplatform.a        \
              $(LIBGCC_OBJECT)                         \
              --end-group                              \
        ,[LD],$@ @ $(LD_SCRIPT))
ifneq ($(OSTYPE),cmd)
	chmod a-x $@
endif
	$(UPDATETM) -r $@ $(DOTSWEETADA)
	$(call brief-command, \
        $(OBJDUMP) -dx $@ > $(KERNEL_BASENAME).lst \
        ,[OBJDUMP],$(KERNEL_BASENAME).lst)
	$(call brief-command, \
        $(OBJDUMP) -Sdx $@ > $(KERNEL_BASENAME).src.lst \
        ,[OBJDUMP-S],$(KERNEL_BASENAME).src.lst)
	$(call brief-command, \
        $(READELF) $@ > $(KERNEL_BASENAME).elf.lst \
        ,[READELF],$(KERNEL_BASENAME).elf.lst)
	@$(call echo-print,"")
	@$(call echo-print,"$(PLATFORM): ELF sections dump.")
	@$(call echo-print,"")
ifeq ($(USE_ELFTOOL),Y)
	$(ELFTOOL) -c dumpsections $@
	@$(call echo-print,"")
	$(ELFTOOL)                            \
          -p "Kernel entry point: "           \
          -c findsymbol=$(KERNEL_ENTRY_POINT) \
          $@
else
	$(SIZE) $@
	$(ELFSYMBOL)                \
          -p "Kernel entry point: " \
          -e "$(TOOLCHAIN_NM)"      \
          $(KERNEL_ENTRY_POINT)     \
          $@
endif
	@$(call echo-print,"")

#
# Auxiliary targets.
#

.PHONY: kernel-lib-obj-dir
kernel-lib-obj-dir:
ifeq ($(OSTYPE),cmd)
	IF NOT EXIST $(LIBRARY_DIRECTORY)\ $(MKDIR) $(LIBRARY_DIRECTORY)
	IF NOT EXIST $(OBJECT_DIRECTORY)\ $(MKDIR) $(OBJECT_DIRECTORY)
else
	$(MKDIR) $(LIBRARY_DIRECTORY)
	$(MKDIR) $(OBJECT_DIRECTORY)
endif

$(KERNEL_BASENAME).lst      \
$(KERNEL_BASENAME).src.lst  \
$(KERNEL_BASENAME).elf.lst: $(KERNEL_OUTFILE)

libgnat.lst       \
libgnat.elf.lst   \
libgnarl.lst      \
libgnarl.elf.lst: $(KERNEL_OUTFILE)
	$(OBJDUMP) -Sdx $(LIBGNAT_OBJECT) > libgnat.lst
	$(READELF) $(LIBGNAT_OBJECT) > libgnat.elf.lst
	$(OBJDUMP) -Sdx $(LIBGNARL_OBJECT) > libgnarl.lst
	$(READELF) $(LIBGNARL_OBJECT) > libgnarl.elf.lst

libgcc.lst      \
libgcc.elf.lst: $(KERNEL_OUTFILE)
	$(OBJDUMP) -Sdx $(LIBGCC_OBJECT) > libgcc.lst
	$(READELF) $(LIBGCC_OBJECT) > libgcc.elf.lst

.PHONY: kernel-libinfo
kernel-libinfo:
ifeq ($(USE_LIBGCC),Y)
kernel-libinfo: libgcc.lst libgcc.elf.lst
endif
kernel-libinfo: libgnat.lst libgnat.elf.lst libgnarl.lst libgnarl.elf.lst

.PHONY: kernel-info
kernel-info: kernel-libinfo             \
             $(KERNEL_BASENAME).lst     \
             $(KERNEL_BASENAME).src.lst \
             $(KERNEL_BASENAME).elf.lst

.PHONY: kernel-start
kernel-start:
	@$(call echo-print,"")
ifneq ($(SUBPLATFORM),.)
	@$(call echo-print,"$(PLATFORM)/$(SUBPLATFORM): start kernel build.")
else
	@$(call echo-print,"$(PLATFORM): start kernel build.")
endif
	@$(call echo-print,"")

.PHONY: kernel-end
kernel-end:
	@$(call echo-print,"")
ifneq ($(SUBPLATFORM),.)
	@$(call echo-print,"$(PLATFORM)/$(SUBPLATFORM): kernel compiled successfully.")
else
	@$(call echo-print,"$(PLATFORM): kernel compiled successfully.")
endif
	@$(call echo-print,"")

#
# Main targets.
#

.PHONY: $(KERNEL_BASENAME)
ifneq ($(RTS_INSTALLED),Y)
$(KERNEL_BASENAME):
	$(error Error: no RTS available)
else
$(KERNEL_BASENAME): $(KERNEL_OUTFILE)
endif

.PHONY: all
all: kernel-start       \
     $(KERNEL_BASENAME) \
     kernel-end         \
     kernel-info

#
# Configuration targets.
#

ifeq ($(filter createkernelcfg,$(MAKECMDGOALS)),createkernelcfg)
ifeq ($(OSTYPE),cmd)
PLATFORM_MAKEFILE        := \
  $(PLATFORM_BASE_DIRECTORY)\$(PLATFORM)\Makefile
PLATFORM_CONFIGURATIONIN := \
  $(PLATFORM_BASE_DIRECTORY)\$(PLATFORM)\$(SUBPLATFORM)\configuration.in
else
PLATFORM_MAKEFILE        := \
  $(PLATFORM_BASE_DIRECTORY)/$(PLATFORM)/Makefile
PLATFORM_CONFIGURATIONIN := \
  $(PLATFORM_BASE_DIRECTORY)/$(PLATFORM)/$(SUBPLATFORM)/configuration.in
endif
endif

# create KERNEL_CFGFILE
.PHONY: createkernelcfg
createkernelcfg: kernel-lib-obj-dir
ifneq ($(filter $(PLATFORM),$(PLATFORMS)),)
ifeq ($(OSTYPE),cmd)
	IF NOT EXIST "$(PLATFORM_MAKEFILE)"       \
          ECHO *** Error: Makefile not found.>&2& \
          EXIT /B 1
	IF NOT EXIST "$(PLATFORM_CONFIGURATIONIN)"        \
          ECHO *** Error: configuration.in not found.>&2& \
          EXIT /B 1
else
	if [ ! -e "$(PLATFORM_MAKEFILE)" ] ; then   \
          printf "%s\n"                             \
            "*** Error: Makefile not found." 1>&2 ; \
          exit 1                                  ; \
        fi
	if [ ! -e "$(PLATFORM_CONFIGURATIONIN)" ] ; then    \
          printf "%s\n"                                     \
            "*** Error: configuration.in not found." 1>&2 ; \
          exit 1                                          ; \
        fi
endif
	$(MAKE) distclean
ifeq ($(OSTYPE),cmd)
ifneq ($(SUBPLATFORM),.)
	(ECHO PLATFORM := $(PLATFORM)&ECHO SUBPLATFORM := $(SUBPLATFORM))> $(KERNEL_CFGFILE)
else
	(ECHO PLATFORM := $(PLATFORM))> $(KERNEL_CFGFILE)
endif
else
ifneq ($(SUBPLATFORM),.)
	printf "%s\n%s\n" "PLATFORM := $(PLATFORM)" "SUBPLATFORM := $(SUBPLATFORM)" > $(KERNEL_CFGFILE)
else
	printf "%s\n" "PLATFORM := $(PLATFORM)" > $(KERNEL_CFGFILE)
endif
endif
	@$(call echo-print,"")
ifneq ($(SUBPLATFORM),.)
	@$(call echo-print,"$(PLATFORM)/$(SUBPLATFORM) : $(KERNEL_CFGFILE) created successfully.")
else
	@$(call echo-print,"$(PLATFORM): $(KERNEL_CFGFILE) created successfully.")
endif
	@$(call echo-print,"")
else
	$(error Error: no valid PLATFORM, configuration not created)
endif

define configure-subdirs-command =
$(MAKE) $(MAKE_APPLICATION_ARGS) configure
$(MAKE) $(MAKE_CLIBRARY_ARGS) configure
$(MAKE) $(MAKE_CORE_ARGS) configure
$(MAKE) $(MAKE_CPU_ARGS) configure
$(MAKE) $(MAKE_DRIVERS_ARGS) configure
$(MAKE) $(MAKE_MODULES_ARGS) configure
$(MAKE) $(MAKE_PLATFORM_ARGS) configure
endef

.PHONY: configure-subdirs
configure-subdirs:
	$(configure-subdirs-command)

.PHONY: configure-gnattdi
configure-gnattdi: $(GNATTDI_FILENAME)
$(GNATTDI_FILENAME): $(CONFIGURE_DEPS)
ifeq ($(OSTYPE),cmd)
	-$(call brief-command, \
        $(CHDIR) $(OBJECT_DIRECTORY)                                           && \
        $(ADAC)                                                                   \
                --RTS="$(KERNEL_PARENT_PATH_OBJ)/$(RTS_DIRECTORY)/$(RTS_PATH)"    \
                -gnatet=$(KERNEL_PARENT_PATH_OBJ)/$(GNATTDI_FILENAME)             \
                -c                                                                \
                __tdi__.ads                                                       \
                1>nul 2>nul                                                       \
        ,[ADAC],$(GNATTDI_FILENAME))
else
	-$(call brief-command, \
        $(CHDIR) $(OBJECT_DIRECTORY)                                           && \
        $(ADAC)                                                                   \
                --RTS="$(KERNEL_PARENT_PATH_OBJ)/$(RTS_DIRECTORY)/$(RTS_PATH)"    \
                -gnatet=$(KERNEL_PARENT_PATH_OBJ)/$(GNATTDI_FILENAME)             \
                -c                                                                \
                __tdi__.ads                                                       \
                1> /dev/null 2> /dev/null                                         \
        ,[ADAC],$(GNATTDI_FILENAME))
endif

.PHONY: configure-gnatadc
configure-gnatadc: $(GNATADC_FILENAME)
$(GNATADC_FILENAME): $(CONFIGURE_DEPS) $(GNATADC_FILENAME).in
	$(CREATEGNATADC) $(PROFILE) $(GNATADC_FILENAME).in $(GNATADC_FILENAME)

.PHONY: configure-configuregpr
configure-configuregpr: $(CONFIGUREGPR_FILENAME)
$(CONFIGUREGPR_FILENAME): $(CONFIGURE_DEPS)
	$(CREATECONFIGUREGPR) Configure $(CONFIGUREGPR_FILENAME)

.PHONY: configure-gnatprep
configure-gnatprep: $(GNATPREP_FILES)

.PHONY: configure-linkeradsb
configure-linkeradsb: $(CORE_DIRECTORY)/linker.ads $(CORE_DIRECTORY)/linker.adb

.PHONY: configure-start
configure-start:
	@$(call echo-print,"")
ifneq ($(SUBPLATFORM),.)
	@$(call echo-print,"$(PLATFORM)/$(SUBPLATFORM): start configuration.")
else
	@$(call echo-print,"$(PLATFORM): start configuration.")
endif
	@$(call echo-print,"")

.PHONY: configure-end
configure-end:
	@$(call echo-print,"")
ifneq ($(SUBPLATFORM),.)
	@$(call echo-print,"$(PLATFORM)/$(SUBPLATFORM): configuration completed.")
else
	@$(call echo-print,"$(PLATFORM): configuration completed.")
endif
	@$(call echo-print,"")

.PHONY: configure-aux
CONFIGURE_AUX_DEPS :=
CONFIGURE_AUX_DEPS += prebuild-aux
CONFIGURE_AUX_DEPS += configure-start
CONFIGURE_AUX_DEPS += configure-gnattdi
CONFIGURE_AUX_DEPS += configure-gnatadc
CONFIGURE_AUX_DEPS += configure-configuregpr
CONFIGURE_AUX_DEPS += configure-subdirs
CONFIGURE_AUX_DEPS += configure-gnatprep
CONFIGURE_AUX_DEPS += configure-linkeradsb
CONFIGURE_AUX_DEPS += configure-end
configure-aux: $(CONFIGURE_AUX_DEPS)

.PHONY: configure
configure: clean clean-configure configure-aux infodump
	$(UPDATETM) $(DOTSWEETADA)

DOTSWEETADA_DEPS :=
DOTSWEETADA_DEPS += $(CONFIGURE_DEPS)
DOTSWEETADA_DEPS += $(GNATTDI_FILENAME)
DOTSWEETADA_DEPS += $(GNATADC_FILENAME)
DOTSWEETADA_DEPS += $(CONFIGUREGPR_FILENAME)
DOTSWEETADA_DEPS += $(filter-out $(CONFIGUREGPR_FILENAME),$(GPRBUILD_DEPS))
./$(DOTSWEETADA): $(DOTSWEETADA_DEPS)
ifeq ($(OSTYPE),cmd)
ifneq ($(GNATPREP_FILES),)
	$(RM) $(subst /,\,$(GNATPREP_FILES))
endif
else
ifneq ($(GNATPREP_FILES),)
	$(RM) $(GNATPREP_FILES)
endif
endif
	$(MAKE) clean
	$(configure-subdirs-command)
	$(UPDATETM) $@

#
# Configuration save/restore.
#

.PHONY: configure-save
configure-save:
ifneq ($(CONFIGURE_SAVE_COMMAND),)
	$(CONFIGURE_SAVE_COMMAND)
endif

.PHONY: configure-restore
configure-restore: distclean kernel-lib-obj-dir
ifneq ($(CONFIGURE_RESTORE_COMMAND),)
	$(CONFIGURE_RESTORE_COMMAND)
ifeq ($(REBUILD_RTS),Y)
	$(MAKE) rts
endif
ifeq ($(OSTYPE),cmd)
	IF EXIST $(KERNEL_CFGFILE) $(MAKE) configure
else
	if [ -e $(KERNEL_CFGFILE) ] ; then $(MAKE) configure ; fi
endif
endif

#
# Configuration dump.
#

.PHONY: infodump
infodump:
	@$(call echo-print,"Configuration parameters:")
	@$(call echo-print,"PLATFORM:                $(PLATFORM)")
	@$(call echo-print,"SUBPLATFORM:             $(SUBPLATFORM)")
	@$(call echo-print,"CPU:                     $(CPU)")
ifneq ($(CPU_MODEL),)
	@$(call echo-print,"CPU MODEL:               $(CPU_MODEL)")
endif
ifneq ($(FPU_MODEL),)
	@$(call echo-print,"FPU MODEL:               $(FPU_MODEL)")
endif
	@$(call echo-print,"OSTYPE:                  $(OSTYPE)")
	@$(call echo-print,"SHELL:                   $(SHELL)")
	@$(call echo-print,"SWEETADA PATH:           $(SWEETADA_PATH)")
	@$(call echo-print,"TOOLCHAIN PREFIX:        $(TOOLCHAIN_PREFIX)")
	@$(call echo-print,"TOOLCHAIN NAME:          $(TOOLCHAIN_NAME)")
	@$(call echo-print,"MAKE:                    $(MAKE)")
	@$(call echo-print,"MAKE VERSION:            $(MAKE_VERSION)")
	@$(call echo-print,"BUILD MODE:              $(BUILD_MODE)")
ifeq      ($(BUILD_MODE),GNATMAKE)
	@$(call echo-print,"GNATMAKE VERSION:        $(GNATMAKE_VERSION)")
else ifeq ($(BUILD_MODE),GPRbuild)
	@$(call echo-print,"GPRBUILD PREFIX:         $(GPRBUILD_PREFIX)")
	@$(call echo-print,"GPRBUILD VERSION:        $(GPRBUILD_VERSION)")
endif
ifneq ($(TOOLCHAIN_NAME),)
	@$(call echo-print,"GCC VERSION:             $(GCC_VERSION)")
	@$(call echo-print,"AS VERSION:              $(AS_VERSION)")
	@$(call echo-print,"LD VERSION:              $(LD_VERSION)")
endif
	@$(call echo-print,"GCC MULTIDIR:            $(GCC_MULTIDIR)")
ifeq ($(USE_LIBGCC),Y)
	@$(call echo-print,"LIBGCC FILENAME:         $(LIBGCC_FILENAME)")
endif
ifeq ($(USE_LIBM),Y)
	@$(call echo-print,"LIBM FILENAME:           $(LIBM_FILENAME)")
endif
	@$(call echo-print,"RTS DIRECTORY            $(RTS_DIRECTORY)")
	@$(call echo-print,"RTS:                     $(RTS)")
ifneq ($(RTS),)
	@$(call echo-print,"RTS PATH:                $(RTS_PATH)")
endif
	@$(call echo-print,"GNAT.ADC PROFILE:        $(PROFILE)")
	@$(call echo-print,"ADA MODE:                $(ADA_MODE)")
	@$(call echo-print,"USE CLIBRARY:            $(USE_CLIBRARY)")
	@$(call echo-print,"ELABORATION MODEL:       $(ELABORATION_MODEL)")
	@$(call echo-print,"OPTIMIZATION LEVEL:      $(OPTIMIZATION_LEVEL)")
ifneq ($(TOOLCHAIN_NAME),)
	@$(call echo-print,"ADA GCC SWITCHES (RTS):  $(strip $(ADAC_SWITCHES_RTS))")
	@$(call echo-print,"C GCC SWITCHES (RTS):    $(strip $(CC_SWITCHES_RTS))")
	@$(call echo-print,"GCC SWITCHES (CPU):      $(strip $(GCC_SWITCHES_CPU))")
	@$(call echo-print,"GCC SWITCHES (PLATFORM): $(strip $(GCC_SWITCHES_PLATFORM))")
	@$(call echo-print,"LOWLEVEL FILES:          $(strip $(LOWLEVEL_FILES_PLATFORM))")
	@$(call echo-print,"GCC SWITCHES (LOWLEVEL): $(strip $(GCC_SWITCHES_LOWLEVEL_PLATFORM))")
	@$(call echo-print,"LD SWITCHES (CPU):       $(strip $(LD_SWITCHES_CPU))")
	@$(call echo-print,"LD SWITCHES (PLATFORM):  $(strip $(LD_SWITCHES_PLATFORM))")
	@$(call echo-print,"LD SCRIPT:               $(LD_SCRIPT)")
	@$(call echo-print,"OBJCOPY SWITCHES:        $(strip $(OBJCOPY_SWITCHES_PLATFORM))")
	@$(call echo-print,"OBJDUMP SWITCHES:        $(strip $(OBJDUMP_SWITCHES_PLATFORM))")
endif
ifneq ($(EXTERNAL_OBJECTS),)
	@$(call echo-print,"EXTERNAL OBJECTS:        $(EXTERNAL_OBJECTS)")
endif
ifneq ($(USE_TESTAPPLICATION),)
	@$(call echo-print,"USE TEST APPLICATION:    $(USE_TESTAPPLICATION)")
endif
	@$(call echo-print,"KERNEL ENTRY POINT:      $(KERNEL_ENTRY_POINT)")
	@$(call echo-print,"")

#
# KERNEL_ROMFILE/prebuild/postbuild/session-start/session-end/run/debug targets.
#
# Commands are executed with current directory = SWEETADA_PATH.
#

$(KERNEL_ROMFILE): $(KERNEL_OUTFILE)
ifeq ($(POSTBUILD_ROMFILE),Y)
	$(call brief-command, \
        $(OBJCOPY) $(KERNEL_OUTFILE) $(KERNEL_ROMFILE) \
        ,[OBJCOPY],$(KERNEL_ROMFILE))
ifneq ($(OSTYPE),cmd)
	chmod a-x $(KERNEL_ROMFILE)
endif
endif

.PHONY: prebuild-aux
prebuild-aux: clean clean-configure
	$(MAKE) $(MAKE_PLATFORM_ARGS) prebuild

.PHONY: prebuild
prebuild: prebuild-aux

.PHONY: postbuild
postbuild: $(KERNEL_ROMFILE)
	$(MAKE) $(MAKE_PLATFORM_ARGS) postbuild

.PHONY: session-start
session-start:
ifneq ($(SESSION_START_COMMAND),)
	$(SESSION_START_COMMAND)
else
	$(error Error: no SESSION_START_COMMAND defined)
endif

.PHONY: session-end
session-end:
ifneq ($(SESSION_END_COMMAND),)
	$(SESSION_END_COMMAND)
else
	$(error Error: no SESSION_END_COMMAND defined)
endif

.PHONY: debug-notify-off
debug-notify-off: $(KERNEL_OUTFILE)
ifeq ($(USE_ELFTOOL),Y)
	$(call brief-command, \
        $(ELFTOOL) -c setdebugflag=0x00 $(KERNEL_OUTFILE) \
        ,[ELFTOOL],Debug_Flag=0)
endif

.PHONY: debug-notify-on
debug-notify-on: $(KERNEL_OUTFILE)
ifeq ($(USE_ELFTOOL),Y)
	$(call brief-command, \
        $(ELFTOOL) -c setdebugflag=0x01 $(KERNEL_OUTFILE) \
        ,[ELFTOOL],Debug_Flag=1)
endif

.PHONY: run
run: debug-notify-off
	$(MAKE) NOBUILD=Y postbuild
ifneq ($(RUN_COMMAND),)
	-$(RUN_COMMAND)
else
	$(error Error: no RUN_COMMAND defined)
endif

.PHONY: debug
debug: debug-notify-on
	$(MAKE) NOBUILD=Y postbuild
ifneq ($(DEBUG_COMMAND),)
	-$(DEBUG_COMMAND)
else
	$(error Error: no DEBUG_COMMAND defined)
endif

#
# RTS.
#

.PHONY: rts
rts: clean clean-configure
	$(MAKE)                                  \
                $(MAKE_RTS_ARGS)                 \
                MAKEFLAGS=                       \
                RTS=$(RTS_BUILD)                 \
                GCC_MULTILIBS="$(GCC_MULTILIBS)" \
                all

#
# Cleaning targets.
#

.PHONY: clean
clean:
ifeq ($(OSTYPE),cmd)
	-IF EXIST $(LIBRARY_DIRECTORY)\    \
          $(CHDIR) $(LIBRARY_DIRECTORY) && \
          DEL /F /Q 2>nul *.*
	-IF EXIST $(OBJECT_DIRECTORY)\                \
          $(CHDIR) $(OBJECT_DIRECTORY)             && \
          DEL /F /Q 2>nul *.*                      && \
          $(RMDIR) ..\$(OBJECT_DIRECTORY)\ $(NULL)
else
	$(RM) $(LIBRARY_DIRECTORY)/*
	$(RMDIR) $(OBJECT_DIRECTORY)/*
endif
	$(MAKE) $(MAKE_APPLICATION_ARGS) clean
	$(MAKE) $(MAKE_CLIBRARY_ARGS) clean
	$(MAKE) $(MAKE_CORE_ARGS) clean
ifneq ($(CPU),)
ifeq ($(filter $(CPU),$(CPUS)),$(CPU))
	$(MAKE) $(MAKE_CPU_ARGS) clean
endif
endif
	$(MAKE) $(MAKE_DRIVERS_ARGS) clean
	$(MAKE) $(MAKE_MODULES_ARGS) clean
ifneq ($(PLATFORM),)
ifeq ($(filter $(PLATFORM),$(PLATFORMS)),$(PLATFORM))
	$(MAKE)                             \
                PLATFORM=$(PLATFORM)        \
                SUBPLATFORM=$(SUBPLATFORM)  \
                $(MAKE_PLATFORM_ARGS) clean
endif
endif
	$(RM) $(CLEAN_OBJECTS)

.PHONY: clean-configure
clean-configure:
	$(RM) $(GNATTDI_FILENAME)
	$(RM) $(GNATADC_FILENAME)
	$(RM) $(CONFIGUREGPR_FILENAME)
ifeq ($(OSTYPE),cmd)
ifneq ($(GNATPREP_FILES),)
	$(RM) $(subst /,\,$(GNATPREP_FILES))
endif
	$(RM) $(CORE_DIRECTORY)\linker.ad*
else
ifneq ($(GNATPREP_FILES),)
	$(RM) $(GNATPREP_FILES)
endif
	$(RM) $(CORE_DIRECTORY)/linker.ad*
endif

.PHONY: distclean
distclean: clean
	$(MAKE) $(MAKE_APPLICATION_ARGS) distclean
	$(MAKE) $(MAKE_CLIBRARY_ARGS) distclean
	$(MAKE) $(MAKE_CORE_ARGS) distclean
ifneq ($(CPU),)
	$(MAKE) $(MAKE_CPU_ARGS) distclean
endif
	$(MAKE) $(MAKE_DRIVERS_ARGS) distclean
	$(MAKE) $(MAKE_MODULES_ARGS) distclean
ifneq ($(PLATFORM),)
	$(MAKE)                                 \
                PLATFORM=$(PLATFORM)            \
                SUBPLATFORM=$(SUBPLATFORM)      \
                $(MAKE_PLATFORM_ARGS) distclean
endif
	$(RM) $(DISTCLEAN_OBJECTS)

#
# Check basic tools.
#

.PHONY: make-check
make-check:
	@$(call echo-print,"MAKE VERSION: $(MAKE_VERSION)")
ifeq ($(OSTYPE),cmd)
	IF $(call substring,$(subst .,,$(MAKE_VERSION)),1,2) LSS 43             \
          ECHO *** Warning: SweetAda requires GNU Make version 4.3 or later.>&2
else
	if [ $(call substring,$(subst .,,$(MAKE_VERSION)),1,2) -lt 43 ] ; then                 \
          printf "%s\n" "*** Warning: SweetAda requires GNU Make version 4.3 or later." 1>&2 ; \
        fi
endif

.PHONY: exe-wrapper-check
exe-wrapper-check:
ifeq ($(USE_EXE_WRAPPER),Y)
	$(EXE_WRAPPER) -v
endif

.PHONY: elftool-check
elftool-check:
ifeq ($(USE_ELFTOOL),Y)
	$(ELFTOOL) -v
endif

.PHONY: tools-check
tools-check: make-check exe-wrapper-check elftool-check

#
# Libutils tools.
#

.PHONY: libutils-elftool
libutils-elftool:
	$(MAKE) -C $(LIBUTILS_DIRECTORY)/src/ELFtool clean
	$(MAKE) -C $(LIBUTILS_DIRECTORY)/src/ELFtool all
	$(MAKE) -C $(LIBUTILS_DIRECTORY)/src/ELFtool install

.PHONY: libutils-exe-wrapper
libutils-exe-wrapper:
	$(MAKE) -C $(LIBUTILS_DIRECTORY)/src/EXE-wrapper clean
	$(MAKE) -C $(LIBUTILS_DIRECTORY)/src/EXE-wrapper all
	$(MAKE) -C $(LIBUTILS_DIRECTORY)/src/EXE-wrapper install

#
# Probe variable values.
#
# Example:
# $ VERBOSE= PROBEVARIABLE="PLATFORMS" make probevariable 2> /dev/null
# $ VERBOSE= PROBEVARIABLES="OSTYPE PLATFORMS" make probevariables 2> /dev/null
#

.PHONY: probevariable
probevariable:
	@$(call echo-print,"$($(PROBEVARIABLE))")

.PHONY: probevariables
probevariables:
ifeq ($(OSTYPE),cmd)
	@$(foreach v,$(PROBEVARIABLES),$(call echo-print,"$(v):=$($(v))|")&)
else
	@$(foreach v,$(PROBEVARIABLES),$(call echo-print,"$(v):=$($(v))|");)
endif


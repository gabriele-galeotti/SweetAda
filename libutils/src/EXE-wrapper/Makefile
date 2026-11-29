
#
# Makefile to build EXE-wrapper.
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
# OS
# MSYSTEM
# HOST_CC
# HOST_CC_SWITCHES
# HOST_LD_SWITCHES
#

# detect OS type
# detected OS names: "cmd"/"msys"/"darwin"/"linux"
ifeq ($(OS),Windows_NT)
ifneq ($(MSYSTEM),)
OSTYPE := msys
else
OSTYPE := cmd
endif
else
OSTYPE_UNAME := $(shell uname -s 2> /dev/null)
ifeq      ($(OSTYPE_UNAME),Darwin)
OSTYPE := darwin
else ifeq ($(OSTYPE_UNAME),FreeBSD)
OSTYPE := freebsd
else ifeq ($(OSTYPE_UNAME),Linux)
OSTYPE := linux
else ifeq ($(OSTYPE_UNAME),OpenBSD)
OSTYPE := openbsd
else
$(error Error: no valid OSTYPE)
endif
endif

# define OS commands
ifeq ($(OSTYPE),cmd)
EXEEXT := .exe
# cmd.exe OS commands
CP     := COPY /B /Y 1>nul
MV     := MOVE /Y 1>nul
REM    := REM
RM     := DEL /F /Q 2>nul
else
ifeq ($(OSTYPE),msys)
EXEEXT := .exe
else
EXEEXT :=
endif
# POSIX OS commands
CP     := cp -f
MV     := mv -f
REM    := \#
RM     := rm -f
endif

ifeq      ($(OSTYPE),cmd)
HOST_CC          ?= gcc
HOST_CC_SWITCHES ?= -g -Wall
HOST_LD_SWITCHES ?= -g -mconsole -static
else ifeq ($(OSTYPE),msys)
HOST_CC          ?= gcc
HOST_CC_SWITCHES ?= -g -Wall
HOST_LD_SWITCHES ?= -g -mconsole -static
else ifeq ($(OSTYPE),darwin)
HOST_CC          ?= gcc
HOST_CC_SWITCHES ?= -g -Wall
HOST_LD_SWITCHES ?= -g
else ifeq ($(OSTYPE),freebsd)
HOST_CC          ?= gcc
HOST_CC_SWITCHES ?= -g -Wall
HOST_LD_SWITCHES ?= -g
else ifeq ($(OSTYPE),linux)
HOST_CC          ?= gcc
HOST_CC_SWITCHES ?= -g -Wall
HOST_LD_SWITCHES ?= -g
else ifeq ($(OSTYPE),openbsd)
HOST_CC          ?= gcc
HOST_CC_SWITCHES ?= -g -Wall
HOST_LD_SWITCHES ?= -g
endif

OBJS :=
OBJS += exe-wrapper.o
OBJS += library.o

.PHONY: all
all: exe-wrapper$(EXEEXT)

exe-wrapper$(EXEEXT): $(OBJS)
	$(HOST_CC) -o $@ $(HOST_LD_SWITCHES) $^
exe-wrapper.o: exe-wrapper.c
	$(HOST_CC) -o $@ -c -I. -I.. $(HOST_CC_SWITCHES) $<
library.o: ../library.c
	$(HOST_CC) -o $@ -c -DNO_DLL_HANDLING=1 $(HOST_CC_SWITCHES) $<

.PHONY: install
install: exe-wrapper$(EXEEXT)
ifeq      ($(OSTYPE),cmd)
	$(CP) exe-wrapper$(EXEEXT) ..\..\exe-wrapper-win$(EXEEXT)
else ifeq ($(OSTYPE),msys)
	$(CP) exe-wrapper$(EXEEXT) ../../exe-wrapper-win$(EXEEXT)
else ifeq ($(OSTYPE),darwin)
	$(CP) exe-wrapper$(EXEEXT) ../../exe-wrapper-osx$(EXEEXT)
else ifeq ($(OSTYPE),freebsd)
	$(CP) exe-wrapper$(EXEEXT) ../../exe-wrapper-fbs$(EXEEXT)
else ifeq ($(OSTYPE),linux)
	$(CP) exe-wrapper$(EXEEXT) ../../exe-wrapper-lnx$(EXEEXT)
else ifeq ($(OSTYPE),openbsd)
	$(CP) exe-wrapper$(EXEEXT) ../../exe-wrapper-obs$(EXEEXT)
endif

.PHONY: clean
clean:
	$(RM) $(OBJS) exe-wrapper$(EXEEXT)


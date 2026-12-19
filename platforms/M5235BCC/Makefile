
#
# Platform sub-Makefile
#
# Copyright (C) 2020-2026 Gabriele Galeotti
#
# This work is licensed under the terms of the MIT License.
# Please consult the LICENSE.txt file located in the top-level directory.
#

.POSIX:

ifeq ($(KERNEL_PARENT_PATH),)
$(error Error: invalid KERNEL_PARENT_PATH)
endif
ifeq ($(LIBRARY_DIRECTORY),)
$(error Error: invalid LIBRARY_DIRECTORY)
endif
ifeq ($(OBJECT_DIRECTORY),)
$(error Error: invalid OBJECT_DIRECTORY)
endif

# verbose mode, "Y"/"y"/"1" = enabled
VERBOSE ?=
override VERBOSE := $(subst y,Y,$(subst 1,y,$(VERBOSE)))
export VERBOSE

include $(KERNEL_PARENT_PATH)/Makefile.os.in
include $(KERNEL_PARENT_PATH)/Makefile.ut.in
include $(KERNEL_PARENT_PATH)/Makefile.fn.in

# shorthands
LIB_DIRECTORY     := $(KERNEL_PARENT_PATH)/$(LIBRARY_DIRECTORY)
OBJ_DIRECTORY     := $(KERNEL_PARENT_PATH)/$(OBJECT_DIRECTORY)
DEP_DIRECTORY     := $(OBJ_DIRECTORY)
ifeq ($(OSTYPE),cmd)
LIB_DIRECTORY_CMD := $(subst /,\,$(LIB_DIRECTORY))
OBJ_DIRECTORY_CMD := $(subst /,\,$(OBJ_DIRECTORY))
DEP_DIRECTORY_CMD := $(OBJ_DIRECTORY_CMD)
endif

LIBRARY_NAME := platform

ifneq ($(SUBPLATFORM),.)
CONFIGURE_FILES_PLATFORM := $(foreach f,$(CONFIGURE_FILES_PLATFORM),$(SUBPLATFORM)/$(f))
LD_SCRIPT      := $(SUBPLATFORM)/$(LD_SCRIPT)
LD_SCRIPT_DEPS := $(foreach f,$(LD_SCRIPT_DEPS),$(SUBPLATFORM)/$(f))
endif

OBJECTS_XFORM_1 := $(filter %.S %.c,$(LOWLEVEL_FILES_PLATFORM))
OBJECTS_XFORM_2 := $(OBJECTS_XFORM_1:.S=.o)
OBJECTS_XFORM_3 := $(OBJECTS_XFORM_2:.c=.o)
OBJECTS := $(foreach f,$(OBJECTS_XFORM_3),$(OBJ_DIRECTORY)/$(f))

.PHONY: all
all: $(CONFIGURE_FILES_PLATFORM) $(OBJ_DIRECTORY)/lib$(LIBRARY_NAME).a

.PHONY: configure
configure: clean-configure-files $(CONFIGURE_FILES_PLATFORM) $(LD_SCRIPT)

ifneq ($(CONFIGURE_FILES_PLATFORM),)
$(CONFIGURE_FILES_PLATFORM): % : %.in
	$(PROCESSCFG) $< $@
endif

ifneq ($(wildcard $(LD_SCRIPT).S),)
$(LD_SCRIPT): $(LD_SCRIPT).S $(LD_SCRIPT_DEPS)
	$(call brief-command, \
        $(CPP) -o $@ -C -E -P $< \
        ,[CPP],$<)
else
$(LD_SCRIPT):
endif

.PHONY: linker-script
linker-script: $(LD_SCRIPT)

.PHONY: prebuild
prebuild:
ifneq ($(PREBUILD_COMMAND),)
	$(PREBUILD_COMMAND)
endif

.PHONY: postbuild
postbuild:
ifneq ($(POSTBUILD_COMMAND),)
	$(POSTBUILD_COMMAND)
endif

.PHONY: clean-configure-files
clean-configure-files:
ifneq ($(CONFIGURE_FILES_PLATFORM),)
ifeq ($(OSTYPE),cmd)
	$(RM) $(subst /,\,$(CONFIGURE_FILES_PLATFORM))
else
	$(RM) $(CONFIGURE_FILES_PLATFORM)
endif
endif
ifeq ($(OSTYPE),cmd)
ifneq ($(wildcard $(LD_SCRIPT).S),)
	$(RM) $(subst /,\,$(LD_SCRIPT))
endif
else
ifneq ($(wildcard $(LD_SCRIPT).S),)
	$(RM) $(LD_SCRIPT)
endif
endif

.PHONY: clean
clean:
	$(RM) $(CLEAN_OBJECTS_COMMON)

.PHONY: distclean
distclean: clean-configure-files clean
	$(RM) $(DISTCLEAN_OBJECTS_COMMON)

include $(KERNEL_PARENT_PATH)/Makefile.lb.in


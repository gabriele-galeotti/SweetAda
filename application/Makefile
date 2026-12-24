
#
# Application sub-Makefile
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

# verbose mode, "Y"/"y"/"1" = enabled
VERBOSE ?=
override VERBOSE := $(subst y,Y,$(subst 1,y,$(VERBOSE)))
export VERBOSE

include $(KERNEL_PARENT_PATH)/Makefile.os.in
include $(KERNEL_PARENT_PATH)/Makefile.ut.in
include $(KERNEL_PARENT_PATH)/Makefile.fn.in

.PHONY: configure
configure:
ifneq ($(USE_TESTAPPLICATION),)
ifeq ($(BUILD_MODE),GNATMAKE)
ifeq ($(OSTYPE),cmd)
	(ECHO application%%s&                                      \
         ECHO $(notdir $(USE_TESTAPPLICATION)).ads&                \
         ECHO $(APPLICATION_DIRECTORY)/$(USE_TESTAPPLICATION).ads& \
         ECHO application%%b&                                      \
         ECHO $(notdir $(USE_TESTAPPLICATION)).adb&                \
         ECHO $(APPLICATION_DIRECTORY)/$(USE_TESTAPPLICATION).adb) \
         > $(KERNEL_PARENT_PATH)\$(GNATMAKE_FILEMAPPING_FILENAME)
else
	printf "%s\n%s\n%s\n%s\n%s\n%s\n"                          \
          "application%s"                                          \
          "$(notdir $(USE_TESTAPPLICATION)).ads"                   \
          "$(APPLICATION_DIRECTORY)/$(USE_TESTAPPLICATION).ads"    \
          "application%b"                                          \
          "$(notdir $(USE_TESTAPPLICATION)).adb"                   \
          "$(APPLICATION_DIRECTORY)/$(USE_TESTAPPLICATION).adb"    \
          > $(KERNEL_PARENT_PATH)/$(GNATMAKE_FILEMAPPING_FILENAME)
endif
endif
endif

.PHONY: clean
clean:
	$(RM) $(CLEAN_OBJECTS_COMMON)

.PHONY: distclean
distclean: clean
	$(RM) $(DISTCLEAN_OBJECTS_COMMON)


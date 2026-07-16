################################################################################
# package:nxp - helper makefile
#
# This file is intentionally small. Per-package makefiles live under
# package/nxp/s32/* and implement their own install logic.

include $(sort $(wildcard package/nxp/nxp-net/*/*.mk))
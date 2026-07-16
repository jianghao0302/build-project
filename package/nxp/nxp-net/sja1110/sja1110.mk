###############################################################
# Buildroot package: sja1110 firmware
# Installs files from the local "firmware" directory into
# target/ lib/firmware when the package is selected.
###############################################################
SJA1110_VERSION = ac06f130d512e75edcf98d1a8304edd90055e525
SJA1110_SITE = $(call github,nxp-archive,autoivnsw_sja1110_linux,$(SJA1110_VERSION))
SJA1110_LICENSE = GPL-2.0-only
SJA1110_LICENSE_FILES = COPYING

SJA1110_MODULE_MAKE_OPTS = \
	KERNELDIR=$(LINUX_DIR) \
	TARGET_ARCH=$(ARCH) \
	LOCAL_TOOLCHAIN=$(CROSS_COMPILE) \
	LOCAL_COMPILER=$(CROSS_COMPILE)gcc

# The driver sources are present at the top-level of the fetched tree
SJA1110_MODULE_SUBDIRS = .

# Point the package source to this package directory inside the
# Buildroot tree. TOPDIR is set by Buildroot to the top of the tree.
SJA1110_FIRMWARE_DIR = $(TOPDIR)/package/nxp/nxp-net/sja1110/firmware
SJA1110_UC_FW = $(SJA1110_FIRMWARE_DIR)/sja1110_uc.fw
SJA1110_SWITCH_FW = $(SJA1110_FIRMWARE_DIR)/sja1110_switch.fw

define SJA1110_LINUX_CONFIG_FIXUPS
	# no kernel config fixups required
endef

define SJA1110_APPLY_LOCAL_PATCHES
	$(APPLY_PATCHES) $(@D) $(SJA1110_PKGDIR)/patches
endef
SJA1110_POST_PATCH_HOOKS += SJA1110_APPLY_LOCAL_PATCHES

# Use a proper patch in package/patches to adapt the remove() callback
# to newer kernel prototypes without globally modifying return statements.

define SJA1110_INSTALL_TARGET_CMDS
	# ensure target firmware directory exists
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware
	# copy all firmware files from the package's firmware/ directory
	# to the target's lib/firmware. If there are no files, do not fail.
	cp -a $(SJA1110_FIRMWARE_DIR)/. $(TARGET_DIR)/lib/firmware/ 2>/dev/null || true
endef
SJA1110_POST_INSTALL_TARGET_HOOKS += SJA1110_INSTALL_TARGET_CMDS

# Install modules-load.d entry so the kernel module is loaded at boot
define SJA1110_INSTALL_MODULES_LOAD
	$(INSTALL) -d $(TARGET_DIR)/etc/modules-load.d
	printf "sja1110\n" > $(TARGET_DIR)/etc/modules-load.d/sja1110.conf
endef
SJA1110_POST_INSTALL_TARGET_HOOKS += SJA1110_INSTALL_MODULES_LOAD

$(eval $(kernel-module))
$(eval $(generic-package))


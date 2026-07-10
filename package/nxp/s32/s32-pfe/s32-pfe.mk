################################################################################
# nxp-s32g-pfe
################################################################################

S32_PFE_VERSION = 1.0
S32_PFE_SITE_METHOD = local
S32_PFE_SITE = $(TOPDIR)/package/nxp/s32/s32-pfe/source/pfeng-1.10.0
S32_PFE_LICENSE = Proprietary

# S32_PFE_SOURCE = $(S32_PFE_SITE)/source/$(call qstrip,$(BR2_PACKAGE_S32_PFE_SOURCE_TAR))

S32_PFE_FW_DIR = $(TOPDIR)/package/nxp/s32/s32-pfe/firmware
S32_PFE_FW_VERSION = $(call qstrip,$(BR2_PACKAGE_S32_PFE_FW_VERSION))
S32_PFE_FW_CLASS = $(S32_PFE_FW_DIR)/$(S32_PFE_FW_VERSION)/s32g_pfe_class.fw
S32_PFE_FW_UTIL = $(S32_PFE_FW_DIR)/$(S32_PFE_FW_VERSION)/s32g_pfe_util.fw

S32_PFE_DRIVER_INSTALL_DIR = \
	$(TARGET_DIR)/lib/modules/$(shell $(MAKE) -s -C $(LINUX_DIR) kernelrelease)/kernel/drivers/net/ethernet/nxp/pfe

# helper: compute PLATFORM from TARGET_CROSS basename (strip trailing dash)
S32_PFE_PLATFORM = $(patsubst %-,%,$(notdir $(TARGET_CROSS)))

# relative paths inside the extracted package (topdir/subdir after extraction)
S32_PFE_SUBDIR = sw/linux-pfeng

# Build options passed to upstream Makefile
S32_PFE_MAKE_OPTS = $(TARGET_MAKE_ENV) \
					KERNELDIR="$(LINUX_DIR)" \
					PLATFORM="$(S32_PFE_PLATFORM)" \
					CROSS_COMPILE="$(TARGET_CROSS)" \
					ARCH=$(KERNEL_ARCH)

S32_PFE_MAKE_MASTER_OPTS = $(S32_PFE_MAKE_OPTS) \
								PFE_CFG_MULTI_INSTANCE_SUPPORT=1 \
								PFE_CFG_PFE_MASTER=1
S32_PFE_MAKE_SLAVE_OPTS = $(S32_PFE_MAKE_OPTS) \
								PFE_CFG_MULTI_INSTANCE_SUPPORT=1 \
								PFE_CFG_PFE_MASTER=0

define S32_PFE_DRV_CLEAN
	rm -rf $(S32_PFE_DRIVER_INSTALL_DIR)
	$(MAKE) $(S32_PFE_MAKE_OPTS) -C $(@D)/$(S32_PFE_SUBDIR) drv-clean || true
endef
S32_PFE_PRE_BUILD_HOOKS += S32_PFE_DRV_CLEAN

ifeq ($(BR2_PACKAGE_S32_PFE_MODE_MASTER_SLAVE),y)
define S32_PFE_BUILD_CMDS
	$(MAKE) $(S32_PFE_MAKE_MASTER_OPTS) -C $(@D)/$(S32_PFE_SUBDIR) all || true
	$(MAKE) $(S32_PFE_MAKE_SLAVE_OPTS) -C $(@D)/$(S32_PFE_SUBDIR) all || true
endef
else
define S32_PFE_BUILD_CMDS
	$(MAKE) $(S32_PFE_MAKE_OPTS) -C $(@D)/$(S32_PFE_SUBDIR) all || true
endef
endif

define S32_PFE_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0644 $(@D)/$(S32_PFE_SUBDIR)/pfeng.ko $(S32_PFE_DRIVER_INSTALL_DIR)/pfeng.ko || true
	$(if $(BR2_PACKAGE_S32_PFE_MODE_MASTER_SLAVE),
		$(INSTALL) -D -m 0644 $(@D)/$(S32_PFE_SUBDIR)/pfeng-slave.ko $(S32_PFE_DRIVER_INSTALL_DIR)/pfeng-slave.ko || true
	)

	$(INSTALL) -D -m 0644 $(S32_PFE_FW_CLASS) $(TARGET_DIR)/lib/firmware/$(notdir $(S32_PFE_FW_CLASS))  || true
	cp -a $(S32_PFE_FW_CLASS) $(BINARIES_DIR)/ || true

	$(INSTALL) -D -m 0644 $(S32_PFE_FW_UTIL) $(TARGET_DIR)/lib/firmware/$(notdir $(S32_PFE_FW_UTIL)) || true
endef

$(eval $(generic-package))

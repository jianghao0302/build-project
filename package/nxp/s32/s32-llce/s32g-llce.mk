################################################################################
# nxp-s32g-llce
################################################################################

NXP_S32G_LLCE_VERSION = 1.0
NXP_S32G_LLCE_SITE = $(TOPDIR)/package/nxp/s32/s32g-llce/firmware
NXP_S32G_LLCE_LICENSE = Proprietary

define NXP_S32G_LLCE_INSTALL_TARGET_CMDS
	$(INSTALL_DIR) $(TARGET_DIR)/lib/firmware/nxp/s32/llce
	$(INSTALL_DATA) $(NXP_S32G_LLCE_SITE)/* $(TARGET_DIR)/lib/firmware/nxp/s32/llce/
endef

$(eval $(generic-package))

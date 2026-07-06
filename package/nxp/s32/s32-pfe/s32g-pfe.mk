################################################################################
# nxp-s32g-pfe
################################################################################

NXP_S32G_PFE_VERSION = 1.0
NXP_S32G_PFE_SITE = $(TOPDIR)/package/nxp/s32/s32g-pfe/firmware
NXP_S32G_PFE_LICENSE = Proprietary

define NXP_S32G_PFE_INSTALL_TARGET_CMDS
	$(INSTALL_DIR) $(TARGET_DIR)/lib/firmware/nxp/s32/pfe
	$(INSTALL_DATA) $(NXP_S32G_PFE_SITE)/* $(TARGET_DIR)/lib/firmware/nxp/s32/pfe/
endef

$(eval $(generic-package))

################################################################################
# nxp-s32g-hse
################################################################################

NXP_S32G_HSE_VERSION = 1.0
NXP_S32G_HSE_SITE = $(TOPDIR)/package/nxp/s32/s32g-hse/firmware
NXP_S32G_HSE_LICENSE = Proprietary

define NXP_S32G_HSE_INSTALL_TARGET_CMDS
	$(INSTALL_DIR) $(TARGET_DIR)/lib/firmware/nxp/s32/hse
	$(INSTALL_DATA) $(NXP_S32G_HSE_SITE)/* $(TARGET_DIR)/lib/firmware/nxp/s32/hse/
endef

$(eval $(generic-package))

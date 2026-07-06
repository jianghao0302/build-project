################################################################################
# nxp-s32g-ipcf
################################################################################

NXP_S32G_IPCF_VERSION = 1.0
NXP_S32G_IPCF_SITE = $(TOPDIR)/package/nxp/s32/s32g-ipcf/source
NXP_S32G_IPCF_LICENSE = Proprietary

define NXP_S32G_IPCF_INSTALL_TARGET_CMDS
	$(INSTALL_DIR) $(TARGET_DIR)/lib/firmware/nxp/s32/ipcf
	$(INSTALL_DATA) $(NXP_S32G_IPCF_SITE)/* $(TARGET_DIR)/lib/firmware/nxp/s32/ipcf/
endef

$(eval $(generic-package))

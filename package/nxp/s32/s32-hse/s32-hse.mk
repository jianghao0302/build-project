################################################################################
# s32-hse
################################################################################

S32_HSE_VERSION = $(call qstrip,$(BR2_PACKAGE_S32_HSE_VERSION))
HSE_SOURCE_DIR = $(TOPDIR)/package/nxp/s32/s32-hse/firmware/$(S32_HSE_VERSION)
S32_HSE_SITE = $(HSE_SOURCE_DIR)/HSE_FW_$(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM)XX_$(S32_HSE_VERSION)
S32_HSE_SITE_METHOD = local
S32_HSE_LICENSE = Proprietary

HSE_FW_DIR = hse/bin
HSE_INT_DIR = interface

define S32_HSE_INSTALL_TARGET_CMDS
	$(INSTALL) -d $(TARGET_DIR)/lib/firmware
	$(INSTALL) -M 0644 $(@D)/$(HSE_FW_DIR)/* $(TARGET_DIR)/lib/firmware/
endef

$(eval $(generic-package))

################################################################################
# s32-llce package
################################################################################

S32_LLCE_VERSION = $(call qstrip,$(BR2_PACKAGE_S32_LLCE_FW_VERSION))
ifeq ($(call qstrip,$(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM)),S32G2)
S32_LLCE_SITE = $(TOPDIR)/package/nxp/s32/s32-llce/firmware/$(S32_LLCE_VERSION)/s32g2
else ifeq ($(call qstrip,$(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM)),S32G3)
S32_LLCE_SITE = $(TOPDIR)/package/nxp/s32/s32-llce/firmware/$(S32_LLCE_VERSION)/s32g3
else
$(error Unsupported S32 platform: $(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM))
endif
S32_LLCE_LICENSE = Proprietary
S32_LLCE_SITE_METHOD = local

define S32_LLCE_LINUX_CONFIG_FIXUPS
	$(if $(BR2_PACKAGE_S32_LLCE_CAN) || $(BR2_PACKAGE_S32_LLCE_CAN_MULTHOST),
		$(call KCONFIG_ENABLE_OPT,CONFIG_CAN_LLCE),
		$(call KCONFIG_SET_OPT,CONFIG_CAN_LLCE_CONTROLLER,m))
	$(if $(BR2_PACKAGE_S32_LLCE_LOGGER),
		$(call KCONFIG_ENABLE_OPT,CONFIG_CAN_LLCE),
		$(call KCONFIG_SET_OPT,CONFIG_CAN_LLCE_LOGGER,m))
	$(if $(BR2_PACKAGE_S32_LLCE_LINFLEX) || $(BR2_PACKAGE_S32_LLCE_LPSPI),
		$(call KCONFIG_SET_OPT,CONFIG_LLCE_CORE,m),
		$(call KCONFIG_SET_OPT,CONFIG_NXP_LLCE_MBOX,m))
endef

define S32_LLCE_INSTALL_TARGET_CMDS
	$(if $(BR2_PACKAGE_S32_LLCE_FWLOAD),
		$(INSTALL) -d $(TARGET_DIR)/lib/firmware && \
		cp -a $(@D)/*.bin $(TARGET_DIR)/lib/firmware/ 2>/dev/null || true,
		@echo "LLCE firmware install disabled")
endef

$(eval $(generic-package))

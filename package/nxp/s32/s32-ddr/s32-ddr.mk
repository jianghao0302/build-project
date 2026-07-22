################################################################################
# nxp-s32-ddr
################################################################################

S32_DDR_VERSION = 1.0
S32_DDR_LICENSE = Proprietary
S32_DDR_SITE_METHOD = local

ifeq ($(call qstrip,$(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM)),S32G2)
S32_DDR_ROOT_DIR = $(TOPDIR)/package/nxp/s32/s32-ddr/s32g2
else ifeq ($(call qstrip,$(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM)),S32G3)
S32_DDR_ROOT_DIR = $(TOPDIR)/package/nxp/s32/s32-ddr/s32g3
else
$(error Unsupported S32 platform: $(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM))
endif

ifeq ($(BR2_PACKAGE_S32_DDR_IMPL_FIRMWARE), y)
S32_DDR_IMPL_DIR = $(S32_DDR_ROOT_DIR)/firmware
else ifeq ($(BR2_PACKAGE_S32_DDR_IMPL_SOURCE), y)
S32_DDR_IMPL_DIR = $(S32_DDR_ROOT_DIR)/source
else
$(error "No implementation selected for S32 DDR: \
either BR2_PACKAGE_S32_DDR_IMPL_FIRMWARE or BR2_PACKAGE_S32_DDR_IMPL_SOURCE must be set")
endif
S32_DDR_SITE = $(S32_DDR_IMPL_DIR)

# Ensure no files are installed into the final target image by accident
define S32_DDR_INSTALL_TARGET_CMDS
	# Intentionally empty: DDR artifacts are staged for ATF consumption, not
	# installed into the target root filesystem or image.
endef

$(eval $(generic-package))

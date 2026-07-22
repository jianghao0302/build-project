################################################################################
# nxp-s32g-ipcf
################################################################################

S32_IPCF_VERSION = $(call qstrip,$(BR2_PACKAGE_S32_IPCF_SW_VERSION))
ifneq ($(filter S32G%,$(call qstrip,$(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM))),)
S32_IPCF_SITE = $(TOPDIR)/package/nxp/s32/s32g-ipcf/source/SW32G_IPCF_$(S32_IPCF_VERSION)
else
$(error Unsupported S32 platform: $(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM))
endif
S32_IPCF_SITE_METHOD = local
S32_IPCF_LICENSE = Proprietary

ifeq ($(call qstrip,$(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM)),S32G2)
PLATFORM_FLAVOR = "s32g2"
else ifeq ($(call qstrip,$(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM)),S32G3)
PLATFORM_FLAVOR = "s32g3"
else
$(error Unsupported S32 platform: $(BR2_PACKAGE_NXP_S32_MAIN_PLATFORM))
endif

ifeq ($(BR2_PACKAGE_S32_IPCF_SINGLE_INSTANCE),y)
KERNEL_APP = "sample"
USER_APP = "sample_user"
else ifeq ($(BR2_PACKAGE_S32_IPCF_MULTI_INSTANCE),y)
KERNEL_APP = "sample_multi_instance"
USER_APP = "sample_multi_instance_user"
else
KERNEL_APP = "sample sample_multi_instance"
USER_APP = "sample_user sample_multi_instance_user"
endif

# Build options passed to upstream Makefile
S32_IPCF_KERNEL_MAKE_OPTS = $(TARGET_MAKE_ENV) \
					apps=$(KERNEL_APP) \
					KERNELDIR="$(LINUX_DIR)" \
					PLATFORM_FLAVOR="$(PLATFORM_FLAVOR)" 

S32_IPCF_USER_MAKE_OPTS = $(TARGET_MAKE_ENV) \
					apps=$(USER_APP) \
					PLATFORM_FLAVOR="$(PLATFORM_FLAVOR)" 

define S32_IPCF_BUILD_CMDS
	$(MAKE) -f $(@D)/makefile_samples $(S32_IPCF_KERNEL_MAKE_OPTS) clean || true
	$(MAKE) -f $(@D)/makefile_samples $(S32_IPCF_KERNEL_MAKE_OPTS) all || true
	$(MAKE) -f $(@D)/makefile_samples $(S32_IPCF_USER_MAKE_OPTS) clean || true
	$(MAKE) -f $(@D)/makefile_samples $(S32_IPCF_USER_MAKE_OPTS) all || true
endef

S32_IPCF_DRIVER_INSTALL_DIR = \
	$(TARGET_DIR)/lib/modules/$(shell $(MAKE) -s -C $(LINUX_DIR) kernelrelease)/kernel/drivers/ipc-shm

S32_IPCF_ELF_INSTALL_DIR = \
	$(TARGET_DIR)/bin


define S32_IPCF_INSTALL_TARGET_CMDS
	$(INSTALL_DIR) $(S32_IPCF_DRIVER_INSTALL_DIR)
	for app in $(call qstrip,$(KERNEL_APP)); do \
		$(INSTALL) -m 0755 $(@D)/$app/*.ko $(S32_IPCF_DRIVER_INSTALL_DIR)/ || true; \
	done

	for app in $(call qstrip,$(USER_APP)); do \
		$(INSTALL) -m 0755 $(@D)/$app/*.elf $(S32_IPCF_ELF_INSTALL_DIR)/ || true; \
	done
endef

$(eval $(generic-package))

################################################################################
# pkcs11-hse
################################################################################

PKCS11_HSE_SITE = git://github.com/nxp-auto-linux/pkcs11-hse
PKCS11_HSE_SITE_METHOD = git
PKCS11_HSE_LICENSE = BSD-3-Clause
PKCS11_HSE_LICENSE_FILES = LICENSE.BSD
PKCS11_HSE_DEPENDENCIES = libp11 openssl s32-hse
PKCS11_HSE_INSTALL_STAGING = YES

PKCS11_HSE_EXTRA_OEMAKE = \
	CROSS_COMPILE=$(TARGET_PREFIX) \
	HSE_FWDIR=$(STAGING_INCDIR)/hse-interface \
	OPENSSL_DIR=$(STAGING_EXECPREFIXDIR) \
	LIBP11_DIR=$(STAGING_EXECPREFIXDIR)

define PKCS11_HSE_BUILD_CMDS
	$(MAKE) -C $(@D) $(PKCS11_HSE_EXTRA_OEMAKE) || true
endef

define PKCS11_HSE_INSTALL_TARGET_CMDS
	$(INSTALL_DIR) $(TARGET_DIR)/$(libdir)
	if [ -d $(@D)/lib ]; then \
		$(INSTALL) -m 0644 $(@D)/lib/* $(TARGET_DIR)/$(libdir)/ || true; \
	fi
	if [ -d $(@D)/bin ]; then \
		$(INSTALL) -m 0755 $(@D)/bin/* $(TARGET_DIR)/$(bindir)/ || true; \
	fi
	if [ -d $(@D)/include ]; then \
		cp -r $(@D)/include $(TARGET_DIR)/usr/ || true; \
	fi
endef

$(eval $(generic-package))

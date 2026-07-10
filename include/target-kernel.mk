ifeq ($(CORTINA-ACCESS/TARGET_KERNEL_MK_ac290dba),)
CORTINA-ACCESS/TARGET_KERNEL_MK_ac290dba := 8285431f1aff2258fe8e2e6c

include $(TOPDIR)/feeds/feed_ca/include/build-info.mk
include $(TOPDIR)/feeds/feed_ca/include/revision.mk
include $(TOPDIR)/feeds/feed_ca/include/download.mk
include $(TOPDIR)/feeds/feed_ca/include/extend.mk

$(foreach f,$(orderd_feeds),$(eval $(call Kernel/Extra/$f)))

KPatchesDirs = $(CA/PATCHES_DIR)/kernel patches $(EXTRA_KPATCHES_DIRS)
LINUX_KCONFIG_LIST += $(EXTRA_LINUX_KCONFIGS)
KERNEL_FILE_DEPENDS += $(KPatchesDirs) $(LINUX_KCONFIG_LIST)

ifneq ($(CONFIG_CA_IMG_ROOTFS_VERITY_SIG),)
  kernel/files += $(call image/key,rootfs-verity.cert)
endif

ifneq ($(CONFIG_CA_BSP_MODULE_SIGNING),)
  kernel/files += $(call image/key,modules-signing.pem)
endif

override define Kernel/Patch =
	$(if $(QUILT),rm -rf $(LINUX_DIR)/patches; mkdir -p $(LINUX_DIR)/patches)
	$(if $(kernel/files),$(CP) $(kernel/files) $(LINUX_DIR)/)
	find $(LINUX_DIR)/ -name \*.rej -or -name \*.orig | $(XARGS) rm -f
	$(foreach d,$(KPatchesDirs),$(newline)$(call PatchDir,$(LINUX_DIR),$d,platform/))
endef

SOURCE_DATE_EPOCH = $(shell date "+%s")

ifneq ($(CA/BuildType),Release)
  LINUX_SOURCE:=$(CA/linux_tarball)
  LINUX_CAT:=zcat
  define Kernel/Prepare
	$(LINUX_CAT) $(DL_DIR)/$(LINUX_SOURCE) | $(TAR) -C $(KERNEL_BUILD_DIR) $(TAR_OPTIONS)
	$(call kernel/git_info)
	$(call Kernel/Patch)
	touch $(LINUX_DIR)/.scmversion
  endef

  ifneq ($(CONFIG_KERNEL_GIT_CLONE_URI),)
    LINUX_VERSION = $(KERNEL_PATCHVER)$(strip $(LINUX_VERSION-$(KERNEL_PATCHVER)))
    LINUX_DIR/suffix := $(KERNEL_PATCHVER)$(LINUX_VERSION-$(KERNEL_PATCHVER))
    LINUX_DIR = $(KERNEL_BUILD_DIR)/linux-$(LINUX_DIR/suffix)
    KERNEL_MAKEOPTS = -C $(LINUX_DIR) $(KERNEL_MAKE_FLAGS) EXTRA_CFLAGS=-Werror

    ifeq ($(TARGET_BUILD),1)
      STAMP_CONFIGURED = $(LINUX_DIR)/.configured
      PKG_BUILD_DIR = $(LINUX_DIR)
    endif
  endif
endif

endif

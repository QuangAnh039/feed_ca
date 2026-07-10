ifeq ($(CORTINA-ACCESS/REVISION_MK_70c20097),)
CORTINA-ACCESS/REVISION_MK_70c20097 := 03aa0eb82efbd27b33de32ef

#########################################################################
# Revision
#########################################################################
-include $(TOPDIR)/feeds/feed_ca/build-revision.mk
#########################################################################

define git_info
	-mkdir -p $(dir $2)
	echo > $2
	echo define Rev/$(PKG_NAME) >> $2
	echo pkg_source_url = $(PKG_SOURCE_URL) >> $2
	echo git_infix = $(CA/GIT_INFIX)  >> $2
	echo git_ref = `cd $1 && git log -n 1 --pretty=%H` >> $2
	echo endef >> $2;
	echo RevisionPackages += $(PKG_NAME) >> $2;
endef

pkg_git_info = $(call git_info,$(PKG_BUILD_DIR),$(CA/REV_DIR)/$(PKG_NAME).rev)
hostpkg_git_info = $(call git_info,$(HOST_BUILD_DIR),$(CA/REV_DIR)/$(PKG_NAME)-host.rev)

ifeq ($(CA/BuildType),SDK)
  ifeq ($(CA/PACKAGES),1)
    ifeq ($(filter pkg_git_info,$(Hooks/Configure/Post)),)
	Hooks/Configure/Post += pkg_git_info
    endif
    ifeq ($(filter hostpkg_git_info,$(Hooks/HostConfigure/Post)),)
	Hooks/HostConfigure/Post += hostpkg_git_info
    endif
  endif
endif

#########################################################################

define kernel/git_info/init
  PKG_NAME = linux
  PKG_SOURCE_URL = $(call qstrip,$(CONFIG_KERNEL_GIT_CLONE_URI))
  CA/GIT_INFIX = $(KERNEL_PATCHVER)$(strip $(LINUX_VERSION-$(KERNEL_PATCHVER)))
endef

define kernel/git_info/SDK
	$(eval $(call kernel/git_info/init))
	$(call git_info,$(LINUX_DIR),$(CA/REV_DIR)/linux.rev)
endef

kernel/git_info = $(call kernel/git_info/$(CA/BuildType))

#########################################################################

define Rev/PKG_SOURCE_VERSION
  PKG_SOURCE_VERSION/$1 = $(2)
endef

has_revision_info = $(or $(Rev/$1),$(Rev/host/$1))
ifneq ($(strip $(call has_revision_info,$(PKG_NAME))),)
  $(eval $(call Rev/$(PKG_NAME)))
  $(eval $(call Rev/host/$(PKG_NAME)))

  $(eval $(call Rev/PKG_SOURCE_VERSION,$(PKG_NAME),$(git_ref)))
endif

#########################################################################

linux_gitref=$(call qstrip,$(CONFIG_KERNEL_GIT_REF))
ifneq ($(strip $(Rev/linux)),)
   $(eval $(call Rev/linux))
   linux_gitref=$(git_ref)
endif

endif

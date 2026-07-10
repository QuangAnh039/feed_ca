ifeq ($(CORTINA-ACCESS/DOWNLOAD_MK_729e43f6),)
CORTINA-ACCESS/DOWNLOAD_MK_729e43f6 := d3643472489d233491f4b727

#########################################################################
# Download
#########################################################################

include $(INCLUDE_DIR)/download.mk

#========================= Patch =========================================

define CA/Patch/local
  patch_file := $(patch_dir)/$(name).patch
endef

define CA/Patch
  $(eval $(call CA/Patch/$1))
  $(eval $(call CA/Patch/local))

  $(STAMP_CONFIGURED): $(patch_file)
  $(patch_file): $(STAMP_PREPARED)

  $(patch_file):
	-mkdir -p $(patch_dir)
	cd $(git_dir) && git diff $(diffbase) $(gitref) > $$@
endef

#========================= Link =========================================
define CA/Download/Link/Defaults
  FILE:=$(PKG_SOURCE)
endef

CA/Link = $(LN) `realpath --relative-to=$1 $2/$3` $1/$3

#========================= git-keep  ==================================

define CA/wrap_mirror
	$(SCRIPT_DIR)/download.pl "$2" "$(FILE)" "$(MIRROR_HASH)" ""  || ( $(1) )
endef

define remove-git =
  find $1 -name .git -o -name .gitignore -o -name .gitmodules -o -name .gitattributes | xargs $(RM) -r
endef

define DownloadMethod/git-keep
	$(call CA/wrap_mirror, \
		echo "Checking out files from the git repository..."; \
		mkdir -p $(TMP_DIR)/dl && \
		cd $(TMP_DIR)/dl && \
		rm -rf $(SUBDIR) && \
		[ \! -d $(SUBDIR) ] && \
		git clone $(OPTS) $(URL) $(SUBDIR) && \
		(cd $(SUBDIR) && git checkout $(SOURCE_VERSION)) && \
		export TAR_TIMESTAMP=`cd $(SUBDIR) && git log -1 --format='@%ct'` && \
		echo "Generating formal git archive (apply .gitattributes rules)" && \
		(cd $(SUBDIR) && git config core.abbrev 8 && \
		git archive --format=tar HEAD --output=../$(SUBDIR).tar.git) && \
		$(if $(filter skip,$(SUBMODULES)),true,$(TAR) --ignore-failed-read -C $(SUBDIR) -f $(SUBDIR).tar.git -r .git .gitmodules 2>/dev/null) && \
		rm -rf $(SUBDIR) && mkdir $(SUBDIR) && \
		$(TAR) -C $(SUBDIR) -xf $(SUBDIR).tar.git && \
		(cd $(SUBDIR) && $(if $(filter skip,$(SUBMODULES)),true,git submodule update --init --recursive -- $(SUBMODULES))&& \
		$(if $(filter yes,$1),true,$(call remove-git,.))) && \
		echo "Packing checkout..." && \
		$(call dl_tar_pack,$(TMP_DIR)/dl/$(FILE),$(SUBDIR)) && \
		mv $(TMP_DIR)/dl/$(FILE) $2/ && \
		rm -rf $(SUBDIR);, \
		$2\
	)
endef

CA/Download/git-keep/pkg = $(call Download/default)

define CA/Download/git-keep
  $(eval $(CA/Download/git-keep/$(1)))

  $3/$(FILE):
	mkdir -p $3
	$(call locked,$(call DownloadMethod/git-keep,$2,$3),$(FILE))
endef

#===================== Integrated ======================================

define CA/Download/Link
  $(eval $(CA/Download/Link/Defaults))
  $(eval $(CA/Download/Link/$1))

  DownloadMethod/link = $(call CA/Link,$(DL_DIR),$1,$(FILE))
  $(DL_DIR)/$(FILE): $1/$(FILE)
endef

CA/Download/$(CONFIG_CA_BSP_DL_LINK) += CA/Download/Link

define CA/Download/Git
  $(eval $(call CA/Download/git-keep,pkg,yes,$1))
endef
CA/Download/$(CONFIG_CA_BSP_DL_GIT) += CA/Download/Git

define CA/Download/Raw
  $(eval $(call CA/Download/git-keep,pkg,no,$(CA/TARBALL_DIR)))

  $(DL_DIR)/$(FILE): $(CA/TARBALL_DIR)/$(FILE)
endef
CA/Download/$(CONFIG_CA_BSP_DL_RAW) += CA/Download/Raw

CA/Download = $(foreach d,$(CA/Download/y),$(call $d,$1)$(newline))

########################################################################
# Kernel Download
########################################################################

CA/linux_tarball = linux-$(linux_gitref).tar.gz

####################### BuildType=Development ##########################

define CA/Download/git-keep/kernel
  $(eval $(call Download/git-kernel))
  MIRROR_HASH = skip
  VERSION=$(linux_gitref)
endef

define CA/Kernel/Download/Development

  $(eval $(call CA/Download/git-keep,kernel,yes,$(CA/DL_DIR)))

  $(DL_DIR)/$(FILE):$(CA/DL_DIR)/$(FILE)
	mkdir -p $(DL_DIR)
	$(call locked, \
		$(call CA/Link,$(DL_DIR),$(CA/DL_DIR),$(FILE)),\
		$(FILE))
endef

####################### BuildType=SDK ###################################

define CA/Patch/kernel
  name = linux-ca
  gitref = $(linux_gitref)
  diffbase = v$(LINUX_UNAME_VERSION)
  patch_dir =  $(CA/PATCHES_GEN_DIR)/kernel
  git_dir = $(LINUX_DIR)
endef

define Download/kernel-tarball
  URL:=@KERNEL/linux/kernel/v$(firstword $(subst ., ,$(LINUX_UNAME_VERSION))).x/
  FILE:=linux-$(LINUX_UNAME_VERSION).tar.xz
  HASH:=$(LINUX_KERNEL_HASH-$(LINUX_UNAME_VERSION))
endef

define CA/Kernel/Download/SDK
  $(eval $(CA/Kernel/Download/Development))

  $(eval $(call CA/Patch,kernel))
  $(eval $(call Download,kernel-tarball))
endef

#########################################################################

CA/Kernel/Download = $(CA/Kernel/Download/$(CA/BuildType))

endif

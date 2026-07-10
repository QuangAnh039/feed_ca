ifeq ($(CORTINA-ACCESS/BUILD_INFO_MK_24d5bbfe),)
CORTINA-ACCESS/BUILD_INFO_MK_24d5bbfe := 72e55f22aefd0bb1cc0ad740

#########################################################################
# Build Information
#########################################################################

CA/BuildType := Release

is/abspath=$(filter /$(patsubst /%,%,$1),$1)
abs/dir=$(if $(call is/abspath,$1),$1,$(TOPDIR)/$1)

CA/DL_DIR := $(call abs/dir,$(firstword $(call qstrip,$(CONFIG_CA_BSP_DL_DIR)) ca-downloads))
CA/PATCHES_DIR := $(CA/DL_DIR)/patches

CA/BIN_DIR := $(TOPDIR)/ca-binary
CA/REV_DIR := $(TOPDIR)/ca-revision
CA/TARBALL_DIR := $(TOPDIR)/ca-tarballs
CA/PATCHES_GEN_DIR := $(CA/TARBALL_DIR)/patches

LINUX_VERSION-6.6 = .73
LINUX_KERNEL_HASH-6.6.73 = d2028db190c201650898be8db1c705e9fe73ab44fc04290b4f7af63514122490

DTBO_DIR/linux/embedded = $(STAGING_DIR)/boot/overlay
DTBO_DIR/linux/runtime = $(STAGING_DIR)/boot/overlay/runtime
DTBO_DIR/uboot/embedded = $(STAGING_DIR)/boot/overlay/u-boot

Scripts_DIR/uboot = $(STAGING_DIR)/u-boot/scripts

PLATFORM_DIR ?= $(firstword $(wildcard $(TOPDIR)/target/linux/feeds/$(BOARD) $(TOPDIR)/target/linux/$(BOARD)))
PLATFORM_SUBDIR ?= $(PLATFORM_DIR)$(if $(SUBTARGET),/$(SUBTARGET))

wildcard_w/o_sort= $(foreach d,$1,$(wildcard $d))

image/keydir/default = $(PLATFORM_SUBDIR)/keys $(PLATFORM_DIR)/keys
image/keydir=$(firstword $(call wildcard_w/o_sort,$(image/keydir/default)))
image/key = $(image/keydir)/$1

partitions/dir/default = \
	$(PLATFORM_SUBDIR)/partitions \
	$(PLATFORM_DIR)/partitions \
	$(TOPDIR)/feeds/feed_ca/targets/generic/partitions
partitions/dir = $(firstword $(call wildcard_w/o_sort,$(partitions/dir/default)))

partitions/table/$(CONFIG_CA_BSP_BOOT_MEM) = $(call partitions/dir)/mem.mk
partitions/table/$(CONFIG_CA_BSP_BOOT_EMMC) = $(call partitions/dir)/emmc.mk
partitions/table/$(CONFIG_CA_BSP_BOOT_PNAND) = $(call partitions/dir)/pnand.mk
partitions/table/$(CONFIG_CA_BSP_BOOT_SPINAND) = $(call partitions/dir)/spinand.mk

CA/Partitions/Table = $(partitions/table/y)

endif

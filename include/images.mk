ifeq ($(CORTINA-ACCESS/IMAGES_MK_82585f80),)
CORTINA-ACCESS/IMAGES_MK_82585f80 := c6b55056b400d7374d9b4831

IMG_BUILD_BASE_DIR = $(KDIR)/images
IMAGES_VARS_MK = $(IMG_BUILD_BASE_DIR)/.images_vars.mk
IMAGES_DEPENDS_MK = $(IMG_BUILD_BASE_DIR)/.images_depends.mk
ifeq ($(META),0811)
  include $(IMAGES_VARS_MK)
endif

compute = $(PYTHON) -c 'import os;print( $1 )'
ca/filesize = $(PYTHON) -c 'import os;print(os.path.getsize("$1"))'
ca/align_up = $(call compute,(($1 + ($2 - 1)) // $2) * $2)
ca/align_ceil = $(call compute,(($1 + ($2 - 1)) // $2))

filesize/le = $(PYTHON) -c 'import os,sys;sys.exit(0 if (os.path.getsize("$1") <= $2) else 1)'
assert/filesize_le=$(call filesize/le,$1,$2) || (echo '$1 is large than $2$(if $3,:$3)' && false)

comma_list=$(subst $(space),$(comma),$(strip $1))

image/dir=$(lastword $(notdir $(CURDIR)))

tuple_value=$(word 2,$(subst =, ,$1))
value_lists=$(foreach f,$1,$(call tuple_value,$f))

image/vars_mk = $(IMG_BUILD_BASE_DIR)/.image_$1_vars.mk
image/depends_mk = $(IMG_BUILD_BASE_DIR)/.image_$1_depends.mk
image/one/target= $1/$2
image/targets = $(foreach d,$1,$(call image/one/target,$d,$2))
image/one/var= $1/$2
image/many/vars= $(addprefix $1+=,$2)
image/vars = $(foreach v,$2,$(call image/one/var,$1,$v))

IMG_BUILD_DIR ?= $(IMG_BUILD_BASE_DIR)/$(image_name)
CA/Image/Deploy ?= $(if $(Image/Assets),$(CP) $(Image/Assets) $1)

define CA/Image/defaults
  Image/RelyOn      =
  Image/Variables   =
  Image/Targets     =
  Image/Assets      =
endef

define CA/Image
  $(eval $(call CA/Image/defaults))
  $(eval $(call CA/Image/$1))

  $(call image/depends_mk,$1) : | $(IMG_BUILD_BASE_DIR)
	echo $(call image/targets,$1,deploy) : $(call image/targets,$(Image/RelyOn),deploy) > $(call image/depends_mk,$1)

  $(call image/vars_mk,$1) : | $(IMG_BUILD_BASE_DIR)
	echo $(call image/vars,$1,$(Image/Variables)) | xargs --max-args=1 > $(call image/vars_mk,$1)

  meta : $(call image/depends_mk,$1) $(call image/vars_mk,$1)

  compile: export PATH:=$(STAGING_DIR_HOSTPKG)/usr/bin:$(STAGING_DIR_HOSTPKG)/bin:$(PATH)
  compile: export LD_LIBRARY_PATH=$(STAGING_DIR_HOSTPKG)/lib
  compile: $(Image/Targets)

  deploy: | $(IMG_BUILD_DIR)
	@$(NO_TRACE_MAKE) -f image.mk compile
	$(call CA/Image/Deploy,$(BIN_DIR))

  clean:
	$(RM) -r $(IMG_BUILD_DIR)

  $(IMG_BUILD_BASE_DIR) $(IMG_BUILD_DIR):
	mkdir -p $$(@)

  .PHONY: meta compile deploy clean
endef

################################################################################
# Compressor
################################################################################

define CA/Compressor/gzip
  CA/Compressor/name := gzip
  CA/Compressor/cmd := gzip -nc
  CA/Compressor/suffix= .gz
endef

define CA/Compressor/none
  CA/Compressor/name := none
  CA/Compressor/cmd := cat
  CA/Compressor/suffix :=
endef

define CA/Compressor/zstd
  CA/Compressor/name := zstd
  CA/Compressor/cmd := zstd -T0 --ultra -20 - --stdout
  CA/Compressor/suffix := .zst
endef

################################################################################
# NAND Characteristic and ubifs Parameters
################################################################################

ifneq ($(and $(CONFIG_CA_BSP_NAND_BLOCK_SIZE),$(CONFIG_CA_BSP_NAND_PAGE_SIZE)),)
  define CA/NAND/init
    block_size := $(CONFIG_CA_BSP_NAND_BLOCK_SIZE)
    page_size := $(CONFIG_CA_BSP_NAND_PAGE_SIZE)
  endef

  define CA/NAND/derived
    leb_size := $(shell $(call compute, hex( $(block_size) - 2 * $(page_size))))
    peb_size := $(shell $(call compute, hex( $(block_size) // 1024)))
  endef

  define CA/NAND
    $(eval $(call CA/NAND/init))
    $(eval $(call CA/NAND/derived))
  endef

  leb_cnt  = $(call compute, $(1) * 1024 * 1024 // $(block_size))
  CA/NAND/ubifs_opts = \
      --min-io-size=$(page_size)\
      --leb-size=$(leb_size) \
      --max-leb-cnt=$(shell $(call leb_cnt,$1))

  CA/NAND/ubinize_opts = --min-io-size=$(page_size) --peb-size=$(peb_size)KiB
endif
################################################################################

CA/dtsi2dtbo = dtc --symbols --force --in-format dts --out-format dtb --out $2 $1
CA/dtb2dts = dtc --in-format dtb --out-format dts --out $2 $1
CA/fdtoverlay = fdtoverlay --verbose --input $2 --output $1 $3
CA/MergeDTB = $(if $3,$(call CA/fdtoverlay,$1,$2,$3),$(LN) $2 $1)

converted/dtbo/path = $(addprefix $(IMG_BUILD_DIR)/,$(patsubst %.dtsi,%.dtbo,$(notdir $1)))
define dtbo/conversion
  $(call converted/dtbo/path,$1) : $1
	$(call CA/dtsi2dtbo,$$<,$$@)

  converted_dtbos += $(call converted/dtbo/path,$1)
endef

convert/dtbo/rules = $(foreach i,$1,$(call dtbo/conversion,$i)$(newline))

################################################################################

sign/all/modules = find $1 -type f -a -name "*.ko" | \
	   xargs -I% -n1 $(LINUX_DIR)/scripts/sign-file sha1 $(call image/key,modules-signing.pem) $(call image/key,modules-signing.x509) %


################################################################################

images-info/rootfs-$(CONFIG_CA_IMG_MUBI) += mubi
images-info/rootfs-$(CONFIG_CA_IMG_ROOTFS_VERITY) += rootfs-verity
images-info/rootfs-$(CONFIG_CA_IMG_ROOTFS_ENCRYPT) += rootfs-encrypt
images-info/rootfs-$(CONFIG_TARGET_ROOTFS_SQUASHFS) += rootfs-squashfs
images-info/rootfs-$(CONFIG_TARGET_ROOTFS_UBIFS) += rootfs-ubifs

images-info/rootfs = $(firstword $(images-info/rootfs-y))
images-info/rootfs/file = $($(images-info/rootfs)/rootfs)

ifneq ($(CONFIG_CA_IMG_FIT),)
  images-info/kernel = fit
else
  images-info/kernel = kImage
endif
images-info/kernel/file = $($(images-info/kernel)/kernel)

ifneq ($(CONFIG_CA_IMG_USERDATA),)
  images-info/rootfs_data-$(CONFIG_CA_IMG_USERDATA_UBIFS) ?= user-ubifs
  images-info/rootfs_data-$(CONFIG_CA_IMG_USERDATA_EXT4) ?= user-ext4
  images-info/rootfs_data-$(CONFIG_CA_IMG_USERDATA_F2FS) ?= user-f2fs

  images-info/rootfs_data = $(images-info/rootfs_data-y)
  images-info/rootfs_data/file  = $($(images-info/rootfs_data-y)/rootfs_data)
endif

ifneq ($(CONFIG_CA_IMG_BOOTLOADER_NANDINFO)$(CONFIG_CA_IMG_BOOTLOADER),)
  images-info/bootloader-$(CONFIG_CA_IMG_BOOTLOADER_NANDINFO) ?= gpt-nandinfo
  images-info/bootloader-$(CONFIG_CA_IMG_BOOTLOADER) ?= gpt

  images-info/bootloader = $(images-info/bootloader-y)
  images-info/bootloader/file = $($(images-info/bootloader)/bootloader)
endif

endif

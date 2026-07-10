ifeq ($(CORTINA-ACCESS/KERNEL_MODULES_MK_a69125eb),)
CORTINA-ACCESS/KERNEL_MODULES_MK_a69125eb := fb398a7c7b28a194bbbf0e9e

define KernelPackage/TPS56921-regulator
  SUBMENU := $(I2C_MENU)
  TITLE := TI TPS56921 voltage regulator
  DEPENDS := +kmod-i2c-core +kmod-ca-i2c
  KCONFIG := CONFIG_REGULATOR=y \
              CONFIG_REGULATOR_TPS56921=y
endef
$(eval $(call KernelPackage,TPS56921-regulator))

define KernelPackage/TPS56520-regulator
  SUBMENU := $(I2C_MENU)
  TITLE := TI TPS56520 voltage regulator
  DEPENDS := +kmod-i2c-core +kmod-ca-i2c
  KCONFIG := CONFIG_REGULATOR=y \
              CONFIG_REGULATOR_TPS56520=y
endef
$(eval $(call KernelPackage,TPS56520-regulator))

define KernelPackage/ubi
  SUBMENU := $(OTHER_MENU)
  TITLE := ubi support
  DEPENDS := +CA_BSP_BOOT_PNAND:kmod-ca-nand
  KCONFIG := \
	CONFIG_MTD_UBI=y \
	CONFIG_MTD_UBI_WL_THRESHOLD=4096 \
	CONFIG_MTD_UBI_BEB_LIMIT=20
endef
$(eval $(call KernelPackage,ubi))

define KernelPackage/ubiblock
  SUBMENU:= $(BLOCK_MENU)
  TITLE:= enables read-only UBI block devices support
  KCONFIG:= CONFIG_MTD_UBI_BLOCK=y
  DEPENDS := +kmod-ubi
endef
$(eval $(call KernelPackage,ubiblock))

define KernelPackage/fs-ubifs
  SUBMENU := $(FS_MENU)
  TITLE := UBIFS filesystem support
  DEPENDS:= kmod-ubi
  KCONFIG := \
	CONFIG_UBIFS_FS=y \
	CONFIG_UBIFS_FS_ADVANCED_COMPR=y \
	CONFIG_UBIFS_FS_ZLIB=y \
	CONFIG_UBIFS_FS_LZO=y
endef
$(eval $(call KernelPackage,fs-ubifs))

define KernelPackage/fs-squashfs-builtin
  SUBMENU := $(FS_MENU)
  TITLE := builtin squashfs filesystem
  KCONFIG := CONFIG_SQUASHFS=y
  DEPENDS = +kmod-fs-squashfs
endef
$(eval $(call KernelPackage,fs-squashfs-builtin))

define KernelPackage/fs-ext4-builtin
  SUBMENU := $(FS_MENU)
  TITLE := built-in ext4 filesystem support
  KCONFIG := CONFIG_EXT4_FS=y
  DEPENDS = +kmod-fs-ext4
endef
$(eval $(call KernelPackage,fs-ext4-builtin))

define KernelPackage/fs-overlayfs
  SUBMENU := $(FS_MENU)
  TITLE := Overlayfs filesystem support
  KCONFIG := CONFIG_OVERLAY_FS=y
endef
$(eval $(call KernelPackage,fs-overlayfs))

define KernelPackage/fs-encrypt
  SUBMENU := $(FS_MENU)
  TITLE := Per-file filesystem encryption
  KCONFIG := CONFIG_FS_ENCRYPTION=y
endef
$(eval $(call KernelPackage,fs-encrypt))

define KernelPackage/sysreq
  SUBMENU := $(OTHER_MENU)
  TITLE := Magic SysRq key
  KCONFIG:= \
	CONFIG_MAGIC_SYSRQ=y \
	CONFIG_MAGIC_SYSRQ_DEFAULT_ENABLE=0x1 \
	CONFIG_MAGIC_SYSRQ_SERIAL=y
endef
$(eval $(call KernelPackage,sysreq))

define KernelPackage/hwmon-ina260
  TITLE:=INA260 monitoring support
  KCONFIG:=CONFIG_SENSORS_INA260
  FILES:=$(LINUX_DIR)/drivers/hwmon/ina260.ko
  AUTOLOAD:=$(call AutoProbe,ina260)
  $(call AddDepends/hwmon,+kmod-i2c-core)
endef
$(eval $(call KernelPackage,hwmon-ina260))

define KernelPackage/max7300-gpio-expander
  SUBMENU := $(OTHER_MENU)
  TITLE := Maxim MAX7300 GPIO expander
  KCONFIG=CONFIG_GPIO_MAX7300=y
endef
$(eval $(call KernelPackage,max7300-gpio-expander))

define KernelPackage/cpufreq
  SUBMENU := $(OTHER_MENU)
  TITLE := cpu frequency support
  KCONFIG := \
	CONFIG_PM_OPP=y \
	CONFIG_CPU_FREQ=y \
	CONFIG_CPU_IDLE=y \
	CONFIG_ARM_CPUIDLE=y \
	CONFIG_CPU_IDLE_MULTIPLE_DRIVERS=y \
	CONFIG_CPU_IDLE_GOV_LADDER=y \
	CONFIG_DT_IDLE_STATES=y \
	CONFIG_CPU_FREQ_GOV_ATTR_SET=y \
	CONFIG_CPU_FREQ_GOV_COMMON=y \
	CONFIG_CPU_FREQ_STAT=y \
	CONFIG_CPU_FREQ_DEFAULT_GOV_PERFORMANCE=y \
	CONFIG_CPU_FREQ_GOV_PERFORMANCE=y \
	CONFIG_CPU_FREQ_GOV_POWERSAVE=y \
	CONFIG_CPU_FREQ_GOV_USERSPACE=y \
	CONFIG_CPU_FREQ_GOV_ONDEMAND=y \
	CONFIG_CPU_FREQ_GOV_CONSERVATIVE=y \
	CONFIG_CPU_FREQ_GOV_SCHEDUTIL=y \
	CONFIG_UCLAMP_TASK=n
endef
$(eval $(call KernelPackage,cpufreq))

define KernelPackage/ca-gpio-pca953x
  SUBMENU:=$(OTHER_MENU)
  TITLE:=PCA95xx, TCA64xx, and MAX7310 I/O ports(built-in)
  KCONFIG:=CONFIG_GPIO_PCA953X=y
  DEPENDS:= @GPIO_SUPPORT +kmod-ca-i2c
endef
$(eval $(call KernelPackage,ca-gpio-pca953x))

define KernelPackage/dm-verity
  SUBMENU:=$(BLOCK_MENU)
  TITLE:=Verity target support
  KCONFIG:= \
	  CONFIG_BLK_DEV_DM=y \
	  CONFIG_DM_DEBUG_BLOCK_MANAGER_LOCKING=n \
	  CONFIG_DM_VERITY_FEC=n \
	  CONFIG_DM_VERITY=y \
	  CONFIG_DM_VERITY_VERIFY_ROOTHASH_SIG=n \
	  CONFIG_CRYPTO_SHA256=y
  DEPENDS:= +kmod-dm +kmod-crypto-sha256
  FILES:= $(LINUX_DIR)/drivers/md/dm-bufio.ko \
	$(LINUX_DIR)/drivers/md/dm-verity.ko
endef
$(eval $(call KernelPackage,dm-verity))

define KernelPackage/dm-verity-sig
  SUBMENU:=$(BLOCK_MENU)
  TITLE:= Root hash signature
  KCONFIG := CONFIG_DM_VERITY_VERIFY_ROOTHASH_SIG=y \
	  CONFIG_SYSTEM_TRUSTED_KEYRING=y
  DEPENDS = kmod-dm-verity +kmod-dm-verity-key
endef
$(eval $(call KernelPackage,dm-verity-sig))

define KernelPackage/dm-verity-key
  SUBMENU:=$(BLOCK_MENU)
  TITLE:= root hash signature key for dm-verity
  KCONFIG = CONFIG_SYSTEM_TRUSTED_KEYS="rootfs-verity.cert"
endef
$(eval $(call KernelPackage,dm-verity-key))

define KernelPackage/initrd
  SUBMENU:=$(OTHER_MENU)
  TITLE:=Initramfs/Initrd support
  KCONFIG:= CONFIG_BLK_DEV_INITRD=y CONFIG_RD_ZSTD=y
endef
$(eval $(call KernelPackage,initrd))

define KernelPackage/ipv6-multicast-routing
  SUBMENU:= $(NETWORK_SUPPORT_MENU)
  TITLE:=IPV6 multicast routing
  DEPENDS:=@IPV6
  KCONFIG:= \
	CONFIG_IPV6_MROUTE \
	CONFIG_IPV6_MROUTE_MULTIPLE_TABLES=y \
	CONFIG_IPV6_PIMSM_V2=y
endef
$(eval $(call KernelPackage,ipv6-multicast-routing))

define KernelPackage/switchdev
  SUBMENU:= $(NETWORK_DEVICES_MENU)
  TITLE:=Switch device support
  KCONFIG:= CONFIG_NET_SWITCHDEV=y
endef
$(eval $(call KernelPackage,switchdev))

define KernelPackage/nf-netlink-acct
  SUBMENU:= $(NF_MENU)
  TITLE:=Netfilter netlink acct support
  KCONFIG:= CONFIG_NETFILTER_NETLINK_ACCT
endef
$(eval $(call KernelPackage,nf-netlink-acct))

define KernelPackage/nf-masquerade
  SUBMENU:= $(NF_MENU)
  TITLE:=Netfilter masquerade support
  DEPENDS:= +kmod-nf-nat
  KCONFIG:=CONFIG_IP_NF_TARGET_MASQUERADE
endef
$(eval $(call KernelPackage,nf-masquerade))

define KernelPackage/nf-masquerade6
  SUBMENU:= $(NF_MENU)
  TITLE:=Netfilter IPV6 masquerade support
  DEPENDS:= +kmod-nf-nat6
  KCONFIG:=CONFIG_IP6_NF_TARGET_MASQUERADE
endef
$(eval $(call KernelPackage,nf-masquerade6))


define KernelPackage/cfg80211-linux
  SUBMENU:=$(WIRELESS_MENU)
  TITLE:=cfg80211 - wireless configuration API
  KCONFIG:=CONFIG_CFG80211 \
	CONFIG_NL80211_TESTMODE=y \
	CONFIG_CFG80211_DEVELOPER_WARNINGS=n \
	CONFIG_CFG80211_REG_DEBUG=n \
	CONFIG_CFG80211_DEFAULT_PS=n \
	CONFIG_CFG80211_DEBUGFS=n \
	CONFIG_CFG80211_INTERNAL_REGDB=n \
	CONFIG_CFG80211_CRDA_SUPPORT=n \
	CONFIG_ATH_CARDS=n \
	CONFIG_MWIFIEX=n \
	CONFIG_WILC1000_DRIVER=n \
	CONFIG_CFG80211_WEXT=y
  FILES:=$(LINUX_DIR)/net/wireless/cfg80211.ko
endef
$(eval $(call KernelPackage,cfg80211-linux))

define KernelPackage/module-signing
  TITLE := module signing facility
  KCONFIG := CONFIG_MODULE_SIG=y \
	CONFIG_MODULE_SIG_FORCE=y \
	CONFIG_MODULE_SIG_ALL=n \
	CONFIG_MODULE_SIG_SHA1=y \
	CONFIG_MODULE_SIG_SHA224=n \
	CONFIG_MODULE_SIG_SHA256=n \
	CONFIG_MODULE_SIG_SHA384=n \
	CONFIG_MODULE_SIG_SHA512=n \
	CONFIG_PKCS8_PRIVATE_KEY_PARSER=n \
	CONFIG_PKCS7_TEST_KEY=n \
	CONFIG_SYSTEM_EXTRA_CERTIFICATE=n \
	CONFIG_SECONDARY_TRUSTED_KEYRING=n
  DEPENDS := +kmod-module-signing-key
endef
$(eval $(call KernelPackage,module-signing))

define KernelPackage/module-signing-key
  TITLE := module signing key
  KCONFIG := CONFIG_MODULE_SIG_KEY="modules-signing.pem"
endef
$(eval $(call KernelPackage,module-signing-key))

define KernelPackage/pstore-mtd
  SUBMENU := $(FS_MENU)
  TITLE := pstore on mtd device
  DEPENDS := @CA_BSP_BOOT_MTD +kmod-pstore
  KCONFIG := CONFIG_MTD_PSTORE=y \
	CONFIG_PSTORE_BLK=y CONFIG_PSTORE_CONSOLE=y CONFIG_PSTORE_PMSG=y \
	CONFIG_PSTORE_BLK_BLKDEV="pstore"
endef
$(eval $(call KernelPackage,pstore-mtd))

define KernelPackage/pstore-emmc
  SUBMENU := $(FS_MENU)
  TITLE := pstore on eMMC device
  DEPENDS := @CA_BSP_BOOT_EMMC +kmod-pstore
  KCONFIG := CONFIG_PSTORE_BLK_BLKDEV="PARTLABEL=pstore" \
	CONFIG_PSTORE_BLK=y CONFIG_PSTORE_CONSOLE=y CONFIG_PSTORE_PMSG=y
endef
$(eval $(call KernelPackage,pstore-emmc))

define KernelPackage/spi-loopback-test
  SUBMENU:=$(SPI_MENU)
  TITLE:=SPI Loopback Test Driver
  KCONFIG:=CONFIG_SPI_LOOPBACK_TEST \
          CONFIG_SPI=y \
          CONFIG_SPI_MASTER=y
  FILES:=$(LINUX_DIR)/drivers/spi/spi-loopback-test.ko
endef
$(eval $(call KernelPackage,spi-loopback-test))

define KernelPackage/netdevsim
  SUBMENU:=$(NETWORK_DEVICES_MENU)
  TITLE:=Simulated networking device
  KCONFIG:=CONFIG_NETDEVSIM
  FILES:=$(LINUX_DIR)/drivers/net/netdevsim/netdevsim.ko
endef

define KernelPackage/netdevsim/description
  This driver is a developer testing tool and software model that can
  be used to test various control path networking APIs, especially
  HW-offload related.
endef
$(eval $(call KernelPackage,netdevsim))

define KernelPackage/optee
   SUBMENU := $(OTHER_MENU)
   TITLE := OP-TEE trusted execution environment support
   KCONFIG := CONFIG_TEE=y \
	      CONFIG_OPTEE=y \
	      CONFIG_HW_RANDOM_OPTEE=y \
	      CONFIG_RTC_DRV_OPTEE=n \
	      CONFIG_OPTEE_INSECURE_LOAD_IMAGE=n
endef
$(eval $(call KernelPackage,optee))

endif

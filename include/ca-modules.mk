ifeq ($(CORTINA-ACCESS/CA_MODULES_MK_63a12be4),)
CORTINA-ACCESS/CA_MODULES_MK_63a12be4 := 50e7dac4788e47adb5341181

CORTINA-ACCESS_MENU := Cortina-Access SOC Support

define KernelPackage/ca-spi
  SUBMENU:=$(CORTINA-ACCESS_MENU)
  TITLE:= Cortina-Access SPI host driver
  KCONFIG:= \
	CONFIG_SPI=y \
	CONFIG_SPI_MASTER=y \
	CONFIG_SPI_CORTINA_ACCESS=y \
	CONFIG_BYPASS_SPI_FRAMEWORK=y
endef
$(eval $(call KernelPackage,ca-spi))

define KernelPackage/ca-ipc
  SUBMENU:=$(CORTINA-ACCESS_MENU)
  TITLE:= Cortina-Access IPC driver
  KCONFIG:= \
	CONFIG_CA_HWSEM=y \
	CONFIG_CA_IPC2RCPU=y \
	CONFIG_CA_PELOG=y
endef
$(eval $(call KernelPackage,ca-ipc))

define KernelPackage/ca-i2c
  SUBMENU:=$(CORTINA-ACCESS_MENU)
  TITLE:= Cortina-Access I2c driver
  KCONFIG:= CONFIG_I2C_CORTINA_ACCESS=y
  DEPENDS:=+kmod-i2c-core
endef
$(eval $(call KernelPackage,ca-i2c))

define KernelPackage/ca-nand
  SUBMENU:=$(CORTINA-ACCESS_MENU)
  TITLE:=Cortina-Access P-NAND driver
  DEPENDS:=@CA_BSP_CAP_PNAND
  KCONFIG:= \
	CONFIG_MTD=y \
	CONFIG_MTD_CMDLINE_PARTS=y \
	CONFIG_MTD_BLKDEVS=y\
	CONFIG_MTD_BLOCK=y\
	CONFIG_MTD_OOPS=y \
	CONFIG_MTD_RAW_NAND=y \
	CONFIG_OF_MTD=y \
	CONFIG_MTD_NAND_CORTINA_ACCESS=y
endef
$(eval $(call KernelPackage,ca-nand))

define KernelPackage/ca-mdio
  SUBMENU := $(CORTINA-ACCESS_MENU)
  TITLE := Cortina-Access MDIO bus controller driver
  KCONFIG:= \
	  CONFIG_PHYLIB=y \
	  CONFIG_MDIO=y \
	  CONFIG_MDIO_CA=y
endef
$(eval $(call KernelPackage,ca-mdio))

define KernelPackage/ca-otp
  SUBMENU := $(CORTINA-ACCESS_MENU)
  TITLE := Cortina-Access OTP controller driver
  KCONFIG:= \
	CONFIG_NVMEM=y\
	CONFIG_NVMEM_CA_OTP=y
endef
$(eval $(call KernelPackage,ca-otp))

define KernelPackage/ca-efuse
  SUBMENU := $(CORTINA-ACCESS_MENU)
  TITLE := Cortina-Access e-fuse driver
  KCONFIG:= \
	CONFIG_NVMEM=y\
	CONFIG_NVMEM_CA_EFUSE=y
endef
$(eval $(call KernelPackage,ca-efuse))

define KernelPackage/ca-freq
  SUBMENU := $(CORTINA-ACCESS_MENU)
  TITLE := Cortina-Access CPU frequency scaling driver
  DEPENDS := +kmod-cpufreq
  KCONFIG:= \
	CONFIG_CPUFREQ_DT=y \
	CONFIG_CPUFREQ_DT_PLATDEV=y \
	CONFIG_ARM_CA_CPUFREQ=y
endef
$(eval $(call KernelPackage,ca-freq))

define KernelPackage/ca-leds
  SUBMENU := $(CORTINA-ACCESS_MENU)
  TITLE := Cortina-Access led driver
  KCONFIG := \
	CONFIG_INPUT_LEDS=y \
	CONFIG_NEW_LEDS=y \
	CONFIG_LEDS_CLASS=y \
	CONFIG_LEDS_CA_PHY_2DIR=n \
	CONFIG_LEDS_CA_PHY_2CTRL=n \
	CONFIG_LEDS_CA_PHY_3CTRL=n \
	CONFIG_LEDS_CORTINA_ACCESS=y \
	CONFIG_LEDS_TRIGGERS=y \
	CONFIG_LEDS_TRIGGER_TIMER=y \
	CONFIG_LEDS_TRIGGER_CA_PHY=y \
	CONFIG_LEDS_TRIGGER_DEFAULT_ON=y
endef
$(eval $(call KernelPackage,ca-leds))

define KernelPackage/ca-thermal
  SUBMENU := $(CORTINA-ACCESS_MENU)
  TITLE := Cortina-Access thermal driver
  KCONFIG := CONFIG_CA_THERMAL=y \
	CONFIG_THERMAL_NETLINK=y \
	CONFIG_THERMAL_STATISTICS=y \
	CONFIG_THERMAL_WRITABLE_TRIPS=y \
	CONFIG_CPU_FREQ_THERMAL=y
  DEPENDS = +kmod-thermal
endef
$(eval $(call KernelPackage,ca-thermal))

define KernelPackage/ca-pwm
  SUBMENU := $(CORTINA-ACCESS_MENU)
  TITLE := Cortina-Access PWM driver
  KCONFIG := \
	CONFIG_PWM=y  \
	CONFIG_PWM_CORTINA
  FILES:=$(LINUX_DIR)/drivers/pwm/pwm-cortina.ko
endef
$(eval $(call KernelPackage,ca-pwm))

define KernelPackage/ca-atu
  SUBMENU := $(CORTINA-ACCESS_MENU)
  TITLE := Cortina-Access ATU driver
  KCONFIG := \
	CONFIG_IOMMU_SUPPORT=y \
	CONFIG_CA_ATU=y
endef
$(eval $(call KernelPackage,ca-atu))

define KernelPackage/ca-pll-s2idle
  SUBMENU := $(CORTINA-ACCESS_MENU)
  TITLE := Cortina-Access PLL s2idle support
  DEPENDS = @CA_BSP_CAP_S2IDLE
  KCONFIG := CONFIG_SUSPEND=y \
	     CONFIG_ARCH_CA_PLL_S2IDLE=y
endef
$(eval $(call KernelPackage,ca-pll-s2idle))

endif

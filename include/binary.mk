ifeq ($(CORTINA-ACCESS/BINARY_MK_77b8f2c6),)
CORTINA-ACCESS/BINARY_MK_77b8f2c6 := 60dc6e26f32cd55d3de6cc85

#########################################################################
# Binary Package for Release
#########################################################################

####################### BuildType=SDK ###################################

define BuildTarget/cab/SDK/Defaults
  $(CA/BIN_DIR)/$(PKG_SOURCE): FORCE
	-mkdir $$(@D)
	cd $(PKG_BUILD_DIR)/.pkgdir && \
	tar cvfz $$(@) \
	    --exclude="usr/include" --exclude="usr/src"  \
	    --exclude=".debug"  --exclude='patches' \
	    --exclude="*.installed" \
	    --transform "s/^\./$(PKG_SOURCE_SUBDIR)/" ./*

   $(_pkg_target)compile: $(CA/BIN_DIR)/$(PKG_SOURCE)

   define BuildTarget/cab/SDK/Defaults
   endef
endef

define BuildTarget/cab/SDK/collect
   $(CA/BIN_DIR)/$(PKG_SOURCE): $(PKG_BUILD_DIR)/.pkgdir/$$(1).installed
endef

define BuildTarget/cab/SDK
   $(eval $(BuildTarget/cab/SDK/Init))
   $(eval $(BuildTarget/cab/SDK/Defaults))
   $(eval $(call BuildTarget/cab/SDK/collect,$1))
endef

####################### BuildType=Release ###############################

define BuildTarget/cab/Release/Defaults
  Build/Configure= $(call CA/NOP)
  Build/Compile = $(call CA/NOP)
  Build/InstallDev = cd $(PKG_BUILD_DIR) && tar c . | tar x --strip-components 2 -C $$(1)

  ifneq ($(strip $(PKG_EXTMOD_SUBDIRS)),)
    ifneq ($(strip $(filter-out .,$(PKG_BUILD_DIR))),)
      $(eval $(call mkdirs,$(STAMP_BUILT),\
	  $(addprefix $(PKG_BUILD_DIR)/,$(filter-out .,$(PKG_EXTMOD_SUBDIRS)))))
    endif
  endif

  define BuildTarget/cab/Release/Defaults
  endef
endef

define BuildTarget/cab/Release/install
   define Package/$1/install
	$(call locked,$(CP) $(PKG_BUILD_DIR)/$(1) $$(1)/..,$(1)-copy);
   endef
endef

define BuildTarget/cab/Release
   $(eval $(BuildTarget/cab/Release/Defaults))
   $(eval $(call BuildTarget/cab/Release/install,$1))
endef

BuildTarget/cab = $(call BuildTarget/cab/$(CA/BuildType),$1)$(newline)

endif

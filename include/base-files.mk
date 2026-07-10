ifeq ($(CORTINA-ACCESS/BASE_FILES_MK_4474c54b),)
CORTINA-ACCESS/BASE_FILES_MK_4474c54b := 4017d96dfa0a109715a40fa2

include $(TOPDIR)/feeds/feed_ca/include/extend.mk

define base-files/copydir
	$(CP) $(TOPDIR)/feeds/$1/base-files/* $2/
endef

define feed-base-files/default
  ifneq ($(strip $(wildcard $(TOPDIR)/feeds/$1/base-files)),)
    base-files/$1 = $$(call base-files/copydir,$1,$$1)
    base-files/feeds += base-files/$1
  endif
endef

feed-base-files = $(or $(feed-base-files/$1),$(call feed-base-files/default,$1))
$(foreach f,$(orderd_feeds),$(eval $(call feed-base-files,$f)))

STAMP_CONFIGURED_DEPENDS = $(PKG_BUILD_DIR)/.configured$(if $(DUMP),,_2$(call confvar,$(PKG_CONFIG_DEPENDS)))

define base-files/ca/configure
  $(STAMP_CONFIGURED_DEPENDS): ; touch $$(@)
endef

define Package/base-files/install-target
	$(foreach func,$(base-files/y) $(base-files/feeds),$(newline)$(call $(func),$1))
endef

endif

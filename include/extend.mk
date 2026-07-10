ifeq ($(CORTINA-ACCESS/EXTEND_MK_373efc40),)
CORTINA-ACCESS/EXTEND_MK_373efc40 := 5d0fef49d3228659622c7bd8

include $(INCLUDE_DIR)/feeds.mk

extend_mk = ca-extend.mk
is_extend_feed=$(if $(wildcard $(TOPDIR)/feeds/$1/$(call extend_mk,$1)),$(filter-out feed_ca,$1))
extend_feeds := $(foreach f,$(FEEDS_AVAILABLE),$(if $(call is_extend_feed,$f),$f))

include $(foreach f,$(extend_feeds),$(TOPDIR)/feeds/$f/$(call extend_mk,$f))

ordered_priority=$(sort $(foreach f,$(extend_feeds),$(call feed/priority/$f)))
find_feed_by_priority=$(foreach f,$(extend_feeds),$(if $(filter $(feed/priority/$f),$1),$f))
orderd_feeds = $(foreach p,$(ordered_priority),$(call find_feed_by_priority,$p))

endif

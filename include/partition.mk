ifeq ($(CORTINA-ACCESS/PARTITION_MK_FFC37BAA),)
CORTINA-ACCESS/PARTITION_MK_FFC37BAA := 0A4A2CBF8186C865B2CECCAD

part_name = $(word 1,$(subst =, , $1))
part_size = $(word 2,$(subst @, ,$(subst =, ,$1)))
part_start = $(firstword $(word 3, $(subst @, ,$(subst =, , $1))) $2 0)
part_end = $(shell $(call compute, $(subst M,+,$(call part_start,$1,$2) $(call part_size,$1) 0)))

set_offset = var/offset = $(or $1,0)M
define cleansing
  $(call part_name,$1)=$(call part_size,$1)@$(call part_start,$1,$(var/offset))=$(call part_end,$1,$2)M\
  $(eval $(call set_offset,$(call part_end,$1,$2)))
endef

define partitions/cleansing
  $(eval $(call set_offset))$(foreach p,$1, $(call cleansing,$p,$(var/offset)))
endef

part/name = $(call part_name,$1)
part/size = $(call part_size,$1)
part/offset = $(call part_start,$1)
part/end = $(lastword $(subst @, ,$(subst =, , $1)))

find/part = $(foreach p,$1,$(if $(subst $2,,$(call part/name,$p)),,$p))
find/part/size = $(call part/size,$(call find/part,$1,$2))
find/part/offset = $(call part/offset,$(call find/part,$1,$2))
find/part/end = $(call part/end,$(call find/part,$1,$2))

MiB2KiB = int( $(1:%M=%)*1024 )
MiB2B = int( $(1:%M=%)*1024*1024 )
MiB2B/hex = hex( int($(1:%M=%)*1024*1024) )
MiB2Sector/hex = hex( int($(1:%M=%)*1024*1024//512) )

endif

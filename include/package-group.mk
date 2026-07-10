ifeq ($(CORTINA-ACCESS/PACKAGES_GROUP_MK_b39ac34c),)
CORTINA-ACCESS/PACKAGES_GROUP_MK_b39ac34c := f9d77d62cca8751fe7c59869

ca_basic_packages :=  \
	kmod-ca-network-engine \
	kmod-ca-plat \
	kmod-ca-scfg \
	libca-iros \
	ca-cli

ca_packages := \
	ca-iros \
	ca-iros-scripts \
	iperf3-offload \
	ca-upgrade \
	ca-serdes

sysupgrade_pacakges := \
	ca-upgrade \
	ca-uboot-envtools

pon_packages := \
	libca-oam \
	libca-omci \
	ca-app \
	ponhald

voip_packages := \
	kmod-rtk-voip \
	rtk-voip-apps

iproute2_packages := \
	ip-full \
	tc \
	genl \
	ip-bridge \
	ss

net-tools_packages := \
	net-tools-arp \
	net-tools-hostname \
	net-tools-ifconfig \
	net-tools-netstat \
	net-tools-route \
	net-tools-mii-tool \
	net-tools-iptunnel \
	net-tools-ipmaddr

kmod-network-packages := \
	kmod-ipt-nat

iptables_packages := \
	ip6tables-nft \
	iptables-nft \
	iptables-mod-conntrack-extra \
	iptables-mod-extra \
	iptables-mod-filter \
	iptables-mod-hashlimit \
	iptables-mod-ipopt \
	iptables-mod-iprange \
	iptables-mod-ipsec \
	iptables-mod-nat-extra \
	iptables-mod-nfqueue \
	iptables-mod-physdev \
	iptables-mod-tproxy \
	iptables-mod-u32 \
	ip6tables-mod-nat

kmod-netfilter-packages := \
	kmod-nft-nat \
	kmod-nf-flow \
	kmod-nf-netlink-acct \
	kmod-nf-masquerade \
	kmod-nf-masquerade6

hwcrypto_packages := \
	kmod-spacc \
	spacc-user

ipsec_packages := \
	strongswan \
	strongswan-default \
	strongswan-swanctl \
	strongswan-charon-cmd

opensync_packages := \
	opensync-ca \
	miniupnpd

ppp_packages := \
	rp-pppoe \
	rp-pppoe-server

oss_network_packages := \
	conntrack \
	ebtables \
	dnsmasq \
	ppp \
	ethtool \
	mcproxy \
	$(ppp_packages) \
	$(iproute2_packages) \
	$(net-tools_packages) \
	$(kmod-network-packages) \
	$(iptables_packages) \
	$(kmod-netfilter-packages) \
	$(ipsec_packages)

include $(TOPDIR)/feeds/feed_ca/include/extend.mk
$(foreach f,$(orderd_feeds),$(eval $(call Profile/Extra/$f)))

endif

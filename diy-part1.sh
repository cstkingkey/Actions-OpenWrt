#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#

# Uncomment a feed source
#sed -i 's/^#\(.*helloworld\)/\1/' feeds.conf.default

# commnet out a feed source
echo 'comment out helloworld'
sed -i 's/^\(.*helloworld\)/#\1/' feeds.conf.default

# Add a feed source
#sed -i '$a src-git lienol https://github.com/Lienol/openwrt-package' feeds.conf.default

#echo 'add zerotier feed'
#sed -i '$a src-git zerotier https://github.com/mwarning/zerotier-openwrt.git' feeds.conf.default

#echo 'change feeds'
#sed -i 's/coolsnowwolf\/packages/cstkingkey\/packages\.git;agd/g' feeds.conf.default
 
echo 'Add a feed source'
#echo 'src-git helloworld https://github.com/fw876/helloworld' >>feeds.conf.default
sed -i '1isrc-git passwall https://github.com/Openwrt-Passwall/openwrt-passwall' feeds.conf.default
sed -i '1isrc-git ppackages https://github.com/Openwrt-Passwall/openwrt-passwall-packages' feeds.conf.default
sed -i '1isrc-git rtp2httpd https://github.com/stackia/rtp2httpd.git' feeds.conf.default

# github doesn't support snv anymore.
#svn co https://github.com/vernesong/OpenClash/trunk/luci-app-openclash package/luci-app-openclash
#svn co https://github.com/openwrt/luci/trunk/collections/luci-ssl package/luci-ssl
#sed -i 's/luci-light/luci/g' package/luci-ssl/Makefile
#sed -i 's/include ..\/..\/luci.mk/include $(TOPDIR)\/feeds\/luci\/luci.mk/g' package/luci-ssl/Makefile

if [ "$REPO" == "immortal" ]; then
 echo 'repo specific mod'
 echo 'LINUX_VERSION-6.18 = .70' > include/kernel-6.18
 echo 'LINUX_KERNEL_HASH-6.18.70 = 92226180b2aebb92a50e71842f84d94d032ac5bbca38adbb9fd975ddeba4c31c' >> include/kernel-6.18
fi

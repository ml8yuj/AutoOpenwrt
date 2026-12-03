#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Uncomment a feed source
#sed -i 's/^#\(.*helloworld\)/\1/' feeds.conf.default

# Add a feed source
echo 'src-git helloworld https://github.com/fw876/helloworld' >>feeds.conf.default
#echo 'src-git passwall https://github.com/xiaorouji/openwrt-passwall' >>feeds.conf.default

# ---------------------------------------------------------------
# F7005MV3: allow a single push_ani wire vid
# U-Boot flow table carries both ani_vid=41 and ani_vid=43 as
# untagged+push_ani, which makes zx279133_pon_resolve_l2br_info()
# set push_conflict and return -EOPNOTSUPP, so the L2 bridge never
# arms the PPU (ppu_armed=0, reason=pon_omci_unmapped).
# Dropping the flag lets best_wire_vid stay on the first entry (41),
# which is the one carrying real traffic.
# ---------------------------------------------------------------
PONP=target/linux/zte/patches-7.3/420-net-zx279133-pon.patch
if [ -f "$PONP" ]; then
    sed -i 's/push_conflict || !best_gem/!best_gem/' "$PONP"
    if grep -q 'push_conflict || !best_gem' "$PONP"; then
        echo "!!! PATCH EDIT FAILED: push_conflict still present"
        exit 1
    fi
    echo "=== patched pon resolve line ==="
    grep -n 'best_score <= 0 || !best_gem' "$PONP" || true
else
    echo "!!! PON patch not found: $PONP"
    exit 1
fi
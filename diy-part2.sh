#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# Modify default IP
#sed -i 's/192.168.1.1/192.168.50.5/g' package/base-files/files/bin/config_generate
# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile
# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate

# ==========================================================
# F7005MV3 定制：只编本机 + Docker + U 盘/移动硬盘存储
# 执行时机：zte.config 已 mv 为 .config 之后，make defconfig 之前
# ==========================================================

cat >> .config <<'CFGEOF'

# ---------- 只保留 F7005MV3，关闭其它 4 台 ----------
# CONFIG_TARGET_DEVICE_zte_zx279133_DEVICE_star_sg350h is not set
# CONFIG_TARGET_DEVICE_zte_zx279133_DEVICE_zte_g7615 is not set
# CONFIG_TARGET_DEVICE_zte_zx279133_DEVICE_zte_zxslc-sr1010 is not set
# CONFIG_TARGET_DEVICE_zte_zx279133_DEVICE_zte_zxslc-sr1010-max is not set
CONFIG_TARGET_DEVICE_zte_zx279133_DEVICE_zte_f7005mv3=y

# ---------- Docker 内核依赖 ----------
CONFIG_KERNEL_CGROUP_DEVICE=y
CONFIG_KERNEL_CGROUP_FREEZER=y
CONFIG_KERNEL_CGROUP_NET_CLASSID=y
CONFIG_KERNEL_CGROUP_NET_PRIO=y
CONFIG_KERNEL_OVERLAY_FS=y
CONFIG_KERNEL_VETH=y
CONFIG_KERNEL_POSIX_MQUEUE=y

# ---------- Docker 软件包 ----------
CONFIG_PACKAGE_docker=y
CONFIG_PACKAGE_dockerd=y
CONFIG_PACKAGE_containerd=y
CONFIG_PACKAGE_runc=y
CONFIG_PACKAGE_luci-app-dockerman=y
CONFIG_PACKAGE_luci-i18n-dockerman-zh-cn=y

# ---------- USB 3.0 支持（3.0 口必须，否则只认 2.0） ----------
CONFIG_PACKAGE_kmod-usb3=y
CONFIG_PACKAGE_kmod-usb-dwc3=y

# ---------- U 盘 / 移动硬盘 分区挂载工具 ----------
CONFIG_PACKAGE_luci-app-diskman=y
CONFIG_PACKAGE_parted=y
CONFIG_PACKAGE_usbutils=y

CFGEOF

echo "==== F7005MV3 custom config injected ===="
grep -E 'CONFIG_PACKAGE_(docker|dockerd|containerd|runc|kmod-usb3)' .config

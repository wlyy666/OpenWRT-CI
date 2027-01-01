#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

#安装和更新软件包
UPDATE_PACKAGE() {
	local PKG_NAME=$1
	local PKG_REPO=$2
	local PKG_BRANCH=$3
	local PKG_SPECIAL=$4
	local PKG_LIST=("$PKG_NAME" $5)  # 第5个参数为自定义名称列表
	local REPO_NAME=${PKG_REPO#*/}
	local REPO_PATH="./package/$REPO_NAME"

	echo " "

	# 删除本地可能存在的不同名称的软件包
	for NAME in "${PKG_LIST[@]}"; do
		# 查找匹配的目录
		echo "Search directory: $NAME"
		local FOUND_DIRS=$(find ./feeds/luci/ ./feeds/packages/ -maxdepth 3 -type d -iname "*$NAME*" 2>/dev/null)

		# 删除找到的目录
		if [ -n "$FOUND_DIRS" ]; then
			while read -r DIR; do
				rm -rf "$DIR"
				echo "Delete directory: $DIR"
			done <<< "$FOUND_DIRS"
		else
			echo "Not fonud directory: $NAME"
		fi
	done

	# 克隆 GitHub 仓库
	git clone --depth=1 --single-branch --branch $PKG_BRANCH "https://github.com/$PKG_REPO.git" $REPO_PATH

	# 处理克隆的仓库
	if [[ "$PKG_SPECIAL" == "pkg" ]]; then
		find $REPO_PATH/*/ -maxdepth 3 -type d -iname "*$PKG_NAME*" -prune -exec cp -rf {} ./package \;
		rm -rf $REPO_PATH
	fi
}

# 调用示例
# UPDATE_PACKAGE "OpenAppFilter" "destan19/OpenAppFilter" "master" "" "custom_name1 custom_name2"
# UPDATE_PACKAGE "open-app-filter" "destan19/OpenAppFilter" "master" "" "luci-app-appfilter oaf" 这样会把原有的open-app-filter，luci-app-appfilter，oaf相关组件删除，不会出现coremark错误。

# UPDATE_PACKAGE "包名" "项目地址" "项目分支" "pkg，可选，从大杂烩中单独提取包名插件"
UPDATE_PACKAGE "argon" "jerrykuku/luci-theme-argon" "master"
UPDATE_PACKAGE "momo" "nikkinikki-org/OpenWrt-momo" "main"

if [[ "$WRT_CONFIG" != "IPQ60XX-WIFI-NO" ]]; then
	UPDATE_PACKAGE "aurora" "eamonxg/luci-theme-aurora" "master"
	UPDATE_PACKAGE "aurora-config" "eamonxg/luci-app-aurora-config" "master"
	UPDATE_PACKAGE "fluent" "LazuliKao/luci-theme-fluent" "main"
	UPDATE_PACKAGE "footstrap" "VizzleTF/luci-theme-footstrap" "main"
	UPDATE_PACKAGE "kucat" "sirpdboy/luci-theme-kucat" "master"
	UPDATE_PACKAGE "kucat-config" "sirpdboy/luci-app-kucat-config" "master"
	UPDATE_PACKAGE "shadcn" "eamonxg/luci-theme-shadcn" "main"
	UPDATE_PACKAGE "vantage" "anothaDev/luci-theme-vantage" "main"

	UPDATE_PACKAGE "nikki" "nikkinikki-org/OpenWrt-nikki" "main"
	UPDATE_PACKAGE "openclash" "vernesong/OpenClash" "dev" "pkg"
	UPDATE_PACKAGE "passwall" "Openwrt-Passwall/openwrt-passwall" "main" "pkg"
	UPDATE_PACKAGE "passwall2" "Openwrt-Passwall/openwrt-passwall2" "main" "pkg"
fi

UPDATE_PACKAGE "easytier" "EasyTier/luci-app-easytier" "main"
UPDATE_PACKAGE "qmodem" "FUjr/QModem" "main"
UPDATE_PACKAGE "viking" "VIKINGYFY/packages" "main" "" "axonhub diskmanager gecoosac miniupnpd sing-box luci-app-homeproxy luci-app-timewol luci-app-upnp luci-app-wolplus luci-app-wolultra"

UPDATE_PACKAGE "diskman" "sbwml/luci-app-diskman" "main"
UPDATE_PACKAGE "mosdns" "sbwml/luci-app-mosdns" "v5" "" "v2dat"
UPDATE_PACKAGE "openlist2" "sbwml/luci-app-openlist2" "main"
UPDATE_PACKAGE "qbittorrent" "sbwml/luci-app-qbittorrent" "master" "" "qt6base qt6tools rblibtorrent"
UPDATE_PACKAGE "quickfile" "sbwml/luci-app-quickfile" "main"

UPDATE_PACKAGE "ddns-go" "sirpdboy/luci-app-ddns-go" "main"
UPDATE_PACKAGE "netspeedtest" "sirpdboy/netspeedtest" "main" "" "homebox ookla-speedtest"
UPDATE_PACKAGE "netwizard" "sirpdboy/luci-app-netwizard" "main"
UPDATE_PACKAGE "timecontrol" "sirpdboy/luci-app-timecontrol" "main"

UPDATE_PACKAGE "natmapt" "muink/openwrt-natmapt" "master"
UPDATE_PACKAGE "stuntman" "muink/openwrt-stuntman" "master"
UPDATE_PACKAGE "luci-app-natmapt" "muink/luci-app-natmapt" "master"

UPDATE_PACKAGE "airpi3000m-fancontrol" "LianXia233/luci-app-airpi3000m-fancontrol" "main"
UPDATE_PACKAGE "chfs" "LianXia233/luci-app-chfs" "main"
UPDATE_PACKAGE "fm350" "LianXia233/luci-app-fm350" "main"
UPDATE_PACKAGE "h5000m-netmode" "LianXia233/luci-app-h5000m-netmode" "main"
UPDATE_PACKAGE "mt5700" "LianXia233/luci-app-mt5700" "main"
UPDATE_PACKAGE "mt5700m" "LianXia233/luci-app-mt5700m" "main"
UPDATE_PACKAGE "netmonitor" "LianXia233/luci-app-netmonitor" "main"
UPDATE_PACKAGE "qmodem-generic" "LianXia233/luci-app-qmodem-generic" "main"

# 仅为 x86 主路由引入 ImageBuilder 中的额外插件
if [[ "${WRT_CONFIG^^}" == "X86" ]]; then
	UPDATE_PACKAGE "lucky" "sirpdboy/luci-app-lucky" "main"
	UPDATE_PACKAGE "taskplan" "sirpdboy/luci-app-taskplan" "main"
	UPDATE_PACKAGE "tailscale-community" "Tokisaki-Galaxy/luci-app-tailscale-community" "master"
fi

#更新软件包版本
UPDATE_VERSION() {
	local PKG_NAME=$1
	local PKG_MARK=${2:-false}
	local PKG_FILES=$(find ./package/ ./feeds/packages/ -maxdepth 3 -type f -wholename "*/$PKG_NAME/Makefile")

	if [ -z "$PKG_FILES" ]; then
		echo "$PKG_NAME not found!"
		return
	fi

	echo -e "\n$PKG_NAME version update has started!"

	for PKG_FILE in $PKG_FILES; do
		local PKG_REPO=$(grep -Po "PKG_SOURCE_URL:=https://.*github.com/\K[^/]+/[^/]+(?=.*)" $PKG_FILE)
		local PKG_TAG=$(curl -sL "https://api.github.com/repos/$PKG_REPO/releases" | jq -r "map(select(.prerelease == $PKG_MARK)) | first | .tag_name")

		local OLD_VER=$(grep -Po "PKG_VERSION:=\K.*" "$PKG_FILE")
		local OLD_URL=$(grep -Po "PKG_SOURCE_URL:=\K.*" "$PKG_FILE")
		local OLD_FILE=$(grep -Po "PKG_SOURCE:=\K.*" "$PKG_FILE")
		local OLD_HASH=$(grep -Po "PKG_HASH:=\K.*" "$PKG_FILE")

		local PKG_URL=$([[ "$OLD_URL" == *"releases"* ]] && echo "${OLD_URL%/}/$OLD_FILE" || echo "${OLD_URL%/}")

		local NEW_VER=$(echo $PKG_TAG | sed -E 's/[^0-9]+/\./g; s/^\.|\.$//g')
		local NEW_URL=$(echo $PKG_URL | sed "s/\$(PKG_VERSION)/$NEW_VER/g; s/\$(PKG_NAME)/$PKG_NAME/g")
		local NEW_HASH=$(curl -sL "$NEW_URL" | sha256sum | cut -d ' ' -f 1)

		echo "old version: $OLD_VER $OLD_HASH"
		echo "new version: $NEW_VER $NEW_HASH"

		if [[ "$NEW_VER" =~ ^[0-9].* ]] && dpkg --compare-versions "$OLD_VER" lt "$NEW_VER"; then
			sed -i "s/PKG_VERSION:=.*/PKG_VERSION:=$NEW_VER/g" "$PKG_FILE"
			sed -i "s/PKG_HASH:=.*/PKG_HASH:=$NEW_HASH/g" "$PKG_FILE"
			echo "$PKG_FILE version has been updated!"
		else
			echo "$PKG_FILE version is already the latest!"
		fi
	done
}

#UPDATE_VERSION "软件包名" "测试版，true，可选，默认为否"
#UPDATE_VERSION "sing-box"

#直接追踪 SagerNet/sing-box 最新版本（按语义版本号取最高，含 beta/rc/正式版）
UPDATE_SING_BOX() {
	local PKG_FILE="./package/viking/sing-box/Makefile"
	local PATCH_DIR="./package/viking/sing-box/patches"
	if [ ! -f "$PKG_FILE" ]; then
		PKG_FILE=$(find ./package/ -maxdepth 4 -type f -wholename "*/sing-box/Makefile" | head -n 1)
		PATCH_DIR="$(dirname "$PKG_FILE")/patches"
	fi
	if [ -z "$PKG_FILE" ] || [ ! -f "$PKG_FILE" ]; then
		echo "sing-box Makefile not found, skipping upstream update!"
		return 0
	fi
	if ! grep -q '^PKG_UPSTREAM_VERSION:=' "$PKG_FILE"; then
		echo "$PKG_FILE does not use PKG_UPSTREAM_VERSION, skipping!"
		return 0
	fi

	echo -e "\nsing-box upstream update has started!"
	local OLD_VER=$(grep -m 1 '^PKG_UPSTREAM_VERSION:=' "$PKG_FILE" | cut -d '=' -f 2 | tr -d ' \r')
	local NEW_VER=$(curl -sfL "https://api.github.com/repos/SagerNet/sing-box/releases?per_page=20" | python3 -c '
import json, re, sys
order = {"alpha": 0, "beta": 1, "rc": 2}
best = None
for r in json.load(sys.stdin):
    if r.get("draft"):
        continue
    tag = r.get("tag_name", "").lstrip("v")
    m = re.match(r"^(\d+)\.(\d+)\.(\d+)(?:-(alpha|beta|rc)\.(\d+))?$", tag)
    if not m:
        continue
    maj, mino, pat, pre, pre_n = m.groups()
    key = (int(maj), int(mino), int(pat), 1 if pre is None else 0, order.get(pre, 9), int(pre_n or 0))
    if best is None or key > best[0]:
        best = (key, tag)
print(best[1] if best else "")
')
	if [ -z "$NEW_VER" ]; then
		echo "Failed to query latest SagerNet/sing-box release, keeping $OLD_VER!"
		return 0
	fi
	echo "old version: $OLD_VER"
	echo "new version: $NEW_VER"

	if [ "$OLD_VER" = "$NEW_VER" ]; then
		echo "$PKG_FILE is already the latest upstream version!"
		return 0
	fi

	local IS_NEWER=$(python3 -c '
import re, sys
order = {"alpha": 0, "beta": 1, "rc": 2}
def key(v):
    m = re.match(r"^(\d+)\.(\d+)\.(\d+)(?:-(alpha|beta|rc)\.(\d+))?$", v)
    if not m:
        return None
    maj, mino, pat, pre, pre_n = m.groups()
    return (int(maj), int(mino), int(pat), 1 if pre is None else 0, order.get(pre, 9), int(pre_n or 0))
o, n = key(sys.argv[1]), key(sys.argv[2])
print("yes" if (o and n and n > o) else "no")
' "$OLD_VER" "$NEW_VER")

	if [ "$IS_NEWER" != "yes" ]; then
		echo "Keeping $OLD_VER (upstream $NEW_VER is not newer)."
		return 0
	fi

	local TMP_DIR=$(mktemp -d)
	local TAR_FILE="$TMP_DIR/sing-box-${NEW_VER}.tar.gz"
	local TAR_URL="https://codeload.github.com/SagerNet/sing-box/tar.gz/v${NEW_VER}"
	if ! curl -sfL "$TAR_URL" -o "$TAR_FILE"; then
		echo "Failed to download $TAR_URL, keeping $OLD_VER!"
		rm -rf "$TMP_DIR"
		return 0
	fi

	local NEW_HASH=$(sha256sum "$TAR_FILE" | awk '{print $1}')
	if [ -z "$NEW_HASH" ]; then
		echo "Failed to compute sha256 for $TAR_FILE, keeping $OLD_VER!"
		rm -rf "$TMP_DIR"
		return 0
	fi

	# 仅移除 HomeProxy 专用补丁（AX18/X86 使用 momo，不需要且易随上游版本失效）
	rm -f "$PATCH_DIR"/110-homeproxy-*.patch "$PATCH_DIR"/120-add-homeproxy-*.patch

	# 检查 100-fix-dns-tcp-close.patch 是否仍可干净应用，若上游已合并或冲突则自动跳过
	if [ -f "$PATCH_DIR/100-fix-dns-tcp-close.patch" ]; then
		if tar -xzf "$TAR_FILE" -C "$TMP_DIR" && \
		   ! patch --dry-run -p1 -d "$TMP_DIR/sing-box-${NEW_VER}" < "$PATCH_DIR/100-fix-dns-tcp-close.patch" >/dev/null 2>&1; then
			echo "Removing 100-fix-dns-tcp-close.patch (no longer applies cleanly to $NEW_VER)"
			rm -f "$PATCH_DIR/100-fix-dns-tcp-close.patch"
		fi
	fi

	rm -rf "$TMP_DIR"
	sed -i "s/^PKG_UPSTREAM_VERSION:=.*/PKG_UPSTREAM_VERSION:=$NEW_VER/" "$PKG_FILE"
	sed -i "s/^PKG_RELEASE:=.*/PKG_RELEASE:=1/" "$PKG_FILE"
	sed -i "s/^PKG_HASH:=.*/PKG_HASH:=$NEW_HASH/" "$PKG_FILE"
	echo "$PKG_FILE updated to $NEW_VER (sha256: $NEW_HASH)!"
}
UPDATE_SING_BOX

#引入私有扩展脚本
if [ -f "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh" ]; then
	source "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh"
fi

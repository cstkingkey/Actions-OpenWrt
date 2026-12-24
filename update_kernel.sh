#!/bin/bash
set -e

MAJOR="6.18"
FILE="include/kernel-${MAJOR}"
BASE_URL="https://kernel.org/pub/linux/kernel/v${MAJOR%%.*}.x"

# 1. 读取本地当前版本号（如 .70 -> 6.18.70）
CUR_MINOR=$(grep -E "^LINUX_VERSION-${MAJOR}\s*=" "$FILE" | awk -F'=' '{print $2}' | tr -d ' ')
CUR_VER="${MAJOR}${CUR_MINOR}"

# 2. 从 kernel.org 获取 6.18 分支最新小版本号
SHA_LIST=$(curl -sL "${BASE_URL}/sha256sums.asc")
LATEST_VER=$(echo "$SHA_LIST" | grep -oE "linux-${MAJOR}\.[0-9]+\.tar\.xz" | sed -E 's/linux-(.*)\.tar\.xz/\1/' | sort -V | tail -n1)

if [ -z "$LATEST_VER" ]; then
    echo "错误：无法从 kernel.org 获取 ${MAJOR} 分支的最新版本信息。"
    exit 1
fi

echo "当前本地版本: ${CUR_VER}"
echo "官方最新版本: ${LATEST_VER}"

# 3. 检查是否需要更新（对比版本号）
if [ "$CUR_VER" = "$LATEST_VER" ]; then
    echo "已经是最新版本，无需更新。"
    exit 0
fi

# 防止远程版本号意外低于本地版本
NEWEST=$(printf "%s\n%s\n" "$CUR_VER" "$LATEST_VER" | sort -V | tail -n1)
if [ "$NEWEST" != "$LATEST_VER" ]; then
    echo "当前版本 (${CUR_VER}) 高于远程版本 (${LATEST_VER})，跳过更新。"
    exit 0
fi

# 4. 提取新版本的 SHA256 哈希
HASH=$(echo "$SHA_LIST" | grep "linux-${LATEST_VER}.tar.xz" | awk '{print $1}')
if [ ${#HASH} -ne 64 ]; then
    echo "错误：未能提取到 ${LATEST_VER} 的有效 SHA256 哈希。"
    exit 1
fi

# 5. 更新版本号与哈希到 include/kernel-6.18
NEW_MINOR=".${LATEST_VER##*.}"
sed -i "s/^LINUX_VERSION-${MAJOR}\s*=.*/LINUX_VERSION-${MAJOR} = ${NEW_MINOR}/" "$FILE"

if grep -q "^LINUX_KERNEL_HASH-" "$FILE"; then
    sed -i "s/^LINUX_KERNEL_HASH-.*/LINUX_KERNEL_HASH-${LATEST_VER} = ${HASH}/" "$FILE"
else
    echo "LINUX_KERNEL_HASH-${LATEST_VER} = ${HASH}" >> "$FILE"
fi

echo "已成功更新 ${FILE} 至 ${LATEST_VER} (SHA256: ${HASH})"


# 测试patch是否成功，跳过make target/linux/refresh以降低复杂度
make target/linux/prepare V=s

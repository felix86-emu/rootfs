#!/bin/bash
set -e

build_and_export() {
    local folder=$1
    local name="${folder,,}"
    local out="${folder}.tar.gz"
    sudo docker build -t "$name" "./$folder"
    sudo docker create --name "$name" "$name"
    sudo docker export "$name" | bsdtar -czf - --options xattrheader=SCHILY \
        --exclude=media --exclude=mnt --exclude=root --exclude=srv \
        --exclude=boot --exclude=home --exclude=run --exclude=proc \
        --exclude=sys --exclude=dev --exclude=tmp --exclude=.dockerenv \
        @- > "$out"
    sudo docker rm "$name"
    sudo docker rmi "$name"
}

ALL_ROOTFS=(Ubuntu-26.04 Ubuntu-24.04 Ubuntu-24.04-NoWine Tiny Fedora-Tiny)

options=()
for r in "${ALL_ROOTFS[@]}"; do
    options+=("$r" "" OFF)
done

selected=$(whiptail --checklist "Select rootfses to build:\n\nUse Space to select and Tab to switch focus" 14 60 ${#ALL_ROOTFS[@]} \
    "${options[@]}" 3>&1 1>&2 2>&3) || exit 0

for item in $selected; do
    folder=$(echo "$item" | tr -d '"')
    build_and_export "$folder"
done
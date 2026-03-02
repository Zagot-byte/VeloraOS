#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="Velora"
iso_label="VELORAOS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="VeloraOS by zagot"
iso_application="Velora OS Live"
install_dir="velora"
buildmodes=('iso')
bootmodes=('bios.syslinux'
           'uefi.grub')
pacman_conf="pacman.conf"
airootfs_image_type="erofs"
airootfs_image_tool_options=('-zlzma,109' -E 'ztailpacking')
bootstrap_tarball_compression=(zstd -c -T0 --long -19)
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root/velora/velora-install.sh"]="0:0:755"
)

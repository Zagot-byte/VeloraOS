#!/usr/bin/env bash
# ╔══════════════════════════════════════════════════════════════════╗
# ║    Velora OS — Stage 3: Base System Install                      ║
# ╚══════════════════════════════════════════════════════════════════╝

microcode_detector () {
    CPU=$(grep vendor_id /proc/cpuinfo)
    if [[ "$CPU" == *"AuthenticAMD"* ]]; then
        microcode="amd-ucode"
    else
        microcode="intel-ucode"
    fi
}

network_installer () {
    case $network_choice in
        1)
            ui_gauge_start "Installing Network — IWD"
            ui_gauge_update 20 "Downloading IWD..."
            pacstrap /mnt iwd >/dev/null
            ui_gauge_update 80 "Enabling IWD service..."
            systemctl enable iwd --root=/mnt &>/dev/null
            ui_gauge_update 100 "IWD ready — WiFi only (Intel, built-in DHCP)"
            ui_gauge_end ;;
        2)
            ui_gauge_start "Installing Network — NetworkManager"
            ui_gauge_update 20 "Downloading NetworkManager..."
            pacstrap /mnt networkmanager >/dev/null
            ui_gauge_update 80 "Enabling NetworkManager service..."
            systemctl enable NetworkManager --root=/mnt &>/dev/null
            ui_gauge_update 100 "NetworkManager ready — WiFi + Ethernet"
            ui_gauge_end ;;
        3)
            ui_gauge_start "Installing Network — wpa_supplicant"
            ui_gauge_update 15 "Downloading wpa_supplicant..."
            pacstrap /mnt wpa_supplicant >/dev/null
            ui_gauge_update 50 "Downloading dhcpcd..."
            pacstrap /mnt dhcpcd >/dev/null
            ui_gauge_update 80 "Enabling services..."
            systemctl enable wpa_supplicant --root=/mnt &>/dev/null
            systemctl enable dhcpcd --root=/mnt &>/dev/null
            ui_gauge_update 100 "wpa_supplicant + dhcpcd ready"
            ui_gauge_end ;;
        4)
            ui_gauge_start "Installing Network — dhcpcd"
            ui_gauge_update 30 "Downloading dhcpcd..."
            pacstrap /mnt dhcpcd >/dev/null
            ui_gauge_update 80 "Enabling dhcpcd service..."
            systemctl enable dhcpcd --root=/mnt &>/dev/null
            ui_gauge_update 100 "dhcpcd ready — Ethernet/VM only"
            ui_gauge_end ;;
    esac
}
virt_check () {
    hypervisor=$(systemd-detect-virt)
    case $hypervisor in
        kvm)       pacstrap /mnt qemu-guest-agent &>/dev/null
                   systemctl enable qemu-guest-agent --root=/mnt &>/dev/null ;;
        vmware)    pacstrap /mnt open-vm-tools >/dev/null
                   systemctl enable vmtoolsd --root=/mnt &>/dev/null
                   systemctl enable vmware-vmblock-fuse --root=/mnt &>/dev/null ;;
        oracle)    pacstrap /mnt virtualbox-guest-utils &>/dev/null
                   systemctl enable vboxservice --root=/mnt &>/dev/null ;;
        microsoft) pacstrap /mnt hyperv &>/dev/null
                   systemctl enable hv_fcopy_daemon --root=/mnt &>/dev/null
                   systemctl enable hv_kvp_daemon --root=/mnt &>/dev/null
                   systemctl enable hv_vss_daemon --root=/mnt &>/dev/null ;;
    esac
}

stage3_install () {
    microcode_detector

    ui_gauge_start "Installing Base System"

    ui_gauge_update 10 "Running pacstrap — this may take a while..."
    pacstrap -K /mnt base "$kernel" "$microcode" linux-firmware \
        "$kernel"-headers btrfs-progs grub grub-btrfs rsync \
        efibootmgr snapper reflector snap-pac zram-generator sudo \
        libnewt git curl &>/dev/null

    ui_gauge_update 55 "Setting hostname: ${hostname}..."
    echo "$hostname" > /mnt/etc/hostname

    ui_gauge_update 62 "Generating fstab..."
    genfstab -U /mnt >> /mnt/etc/fstab

    ui_gauge_update 70 "Setting locale (${locale}) and keymap (${kblayout})..."
    sed -i "/^#$locale/s/^#//" /mnt/etc/locale.gen
    echo "LANG=$locale"      > /mnt/etc/locale.conf
    echo "KEYMAP=$kblayout"  > /mnt/etc/vconsole.conf

    ui_gauge_update 80 "Writing /etc/hosts..."
    cat > /mnt/etc/hosts <<EOF
127.0.0.1   localhost
::1         localhost
127.0.1.1   ${hostname}.localdomain   ${hostname}
EOF

    ui_gauge_update 90 "Installing network tools..."
    virt_check
    network_installer

    ui_gauge_update 100 "Base install complete."
    ui_gauge_end
}

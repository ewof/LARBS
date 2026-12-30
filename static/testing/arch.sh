#!/bin/bash

set -e

# Partitioning and formatting must target the same disk.
disk=/dev/sda
command -v pacstrap arch-chroot genfstab >/dev/null
test -b "$disk" || { echo "Missing installation disk $disk" >&2; exit 1; }
pacman -Sy --noconfirm dialog gptfdisk parted dosfstools curl
lsblk "$disk"
mounts=$(lsblk -nr -o MOUNTPOINTS "$disk")
if [[ $mounts =~ [^[:space:]] ]]; then
    echo "Refusing to erase a disk with mounted filesystems or active swap." >&2
    exit 1
fi
dialog --defaultno --title "DON'T BE A BRAINLET!" --yesno "This is an Arch install script that is very rough around the edges.\n\nOnly run this script if you're a big-brane who doesn't mind deleting your entire $disk drive.\n\nThis script is only really for me so I can autoinstall Arch.\n\nt. elwolf"  15 60 || exit 1

dialog --defaultno --title "DON'T BE A BRAINLET!" --yesno "Do you think I'm meming? Only select yes to DELET your entire $disk and reinstall Arch.\n\nTo stop this script, press no."  10 60 || exit 1

dialog --no-cancel --inputbox "Enter a name for your computer." 10 60 2> comp

dialog --defaultno --title "Time Zone select" --yesno "Do you want use the default time zone(America/New_York)?.\n\nPress no for select your own time zone"  10 60 && echo "America/New_York" > tz.tmp || tzselect > tz.tmp

timedatectl set-ntp true

cat <<EOF | gdisk "$disk"
o
y
n


+512M
ef00
n




w
y
EOF
partprobe "$disk"
udevadm settle

yes | mkfs.fat -F32 "${disk}1"
yes | mkfs.ext4 "${disk}2"

mount "${disk}2" /mnt
mkdir -p /mnt/boot
mount "${disk}1" /mnt/boot

pacman -Sy --noconfirm archlinux-keyring

pacstrap /mnt base base-devel linux linux-firmware

genfstab -U /mnt >> /mnt/etc/fstab
cat tz.tmp > /mnt/tzfinal.tmp
rm tz.tmp
mv comp /mnt/etc/hostname
curl -fsSL https://raw.githubusercontent.com/ewof/LARBS/custom/static/testing/chroot.sh -o /mnt/chroot.sh
arch-chroot /mnt bash /chroot.sh
rm /mnt/chroot.sh


dialog --defaultno --title "Final Qs" --yesno "Reboot computer?"  5 30 && reboot
dialog --defaultno --title "Final Qs" --yesno "Return to chroot environment?"  6 30 && arch-chroot /mnt
clear

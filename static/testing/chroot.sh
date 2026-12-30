#!/bin/bash
set -e

zone=$(cat /tzfinal.tmp)
test -f "/usr/share/zoneinfo/$zone"
ln -sf "/usr/share/zoneinfo/$zone" /etc/localtime
hwclock --systohc
rm /tzfinal.tmp

echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen
echo "en_US ISO-8859-1" >> /etc/locale.gen
locale-gen

echo "LANG=en_US.UTF-8" >> /etc/locale.conf

mkinitcpio -P

# Set a unique root password on the console.
passwd

if [ -d /etc/runit/sv ]; then
    pacman --noconfirm --needed -S networkmanager networkmanager-runit ntp-runit cronie-runit
    for service in NetworkManager ntpd cronie; do
        ln -sfn "/etc/runit/sv/$service" "/etc/runit/runsvdir/default/$service"
    done
else
    pacman --noconfirm --needed -S networkmanager
    systemctl enable NetworkManager
fi

pacman --noconfirm --needed -S grub efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg

pacman --noconfirm --needed -S dialog git curl sudo
larbs() { curl -fsSL -O https://raw.githubusercontent.com/ewof/LARBS/custom/static/larbs.sh && bash larbs.sh;}
if dialog --title "Install elwolf's Rice" --yesno "This install script will easily let you access elwolf's Auto-Rice Boostrapping Scripts which automatically install a full rice.\n\nIf you'd like to install this, select yes, otherwise select no.\n\elwolf"  15 60; then larbs; fi

Below is a universal guide to installing Arch Linux, divided into a basic command-line system (with NetworkManager and PulseAudio) and the subsequent installation of a graphical environment (bspwm + sxhkd), with options for any CPU and GPU configuration.

Part 1. Installing a Clean Arch Linux Base System

1. BIOS / UEFI Preparation

Before booting from the installation USB drive, enter the BIOS (press F2, Del, F10, or F12, depending on the manufacturer) and check the following three settings:

- Secure Boot: Disabled (the standard Arch ISO image is not signed).
- Fast Boot: Disabled (fast boot may interfere with the initialization of the USB drive and devices).
- Disk Controller Mode (SATA / NVMe / VMD): select AHCI. On laptops (especially ASUS, Acer, and Lenovo), Intel VMD or RAID mode is often enabled, which prevents the installer from detecting the storage drive.

Save the settings and boot from the USB drive using the Boot Menu (Esc, F8, F11, or F12).

2. Connecting to the Network and Partitioning the Disk

After booting into the installer console (root@archiso ~ #):

1. Connect to the internet:
   - If you are using a wired connection (Ethernet), the internet should work automatically.
   - If you are using Wi-Fi, connect via iwctl:
iwctl
# Inside the shell:
device list # Find the adapter name (usually wlan0)
station wlan0 scan # Scan for networks
station wlan0 get-networks # List available networks
station wlan0 connect "WiFi_Name" # Enter the password
exit
   Check the connection (ping -c 3 archlinux.org) and synchronize the system clock:
timedatectl set-ntp true
2. Partition the storage drive:
   Find your disk name using the lsblk command (for NVMe SSDs, it is usually /dev/nvme0n1; for SATA SSDs/HDDs, it is usually /dev/sda). Launch the partitioning tool:
cfdisk /dev/disk_name
   Select the gpt partition table (for UEFI systems) and create 3 partitions (New -> size -> Type):
   - Partition 1 (Bootloader): 512M -> type EFI System.
   - Partition 2 (Swap): 4G–8G (or based on your RAM capacity if you need hibernation) -> type Linux swap.
   - Partition 3 (System): all remaining space -> type Linux filesystem.
   Select Write (enter yes) and exit (Quit).
3. Format and mount the partitions:
   (The example below is for NVMe; for SATA drives, the partitions will be named /dev/sda1, /dev/sda2, and /dev/sda3):
mkfs.fat -F 32 /dev/nvme0n1p1
mkswap /dev/nvme0n1p2
swapon /dev/nvme0n1p2
mkfs.ext4 /dev/nvme0n1p3

mount /dev/nvme0n1p3 /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/boot

4. Installing the Kernel, Microcode, Networking, and Audio

Choose the microcode package according to your processor:

- For AMD processors — amd-ucode
- For Intel processors — intel-ucode

Install the base system, kernel, firmware, the selected microcode, NetworkManager, and PulseAudio:

pacstrap -K /mnt base linux linux-headers linux-firmware amd-ucode base-devel nano git networkmanager pipewire pipewire-pulse pavucontrol

(Replace amd-ucode with intel-ucode if you have an Intel processor).

Generate the filesystem table and enter the installed system:

genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt

4. Basic System Configuration and GRUB Bootloader

Perform the configuration inside arch-chroot:

# 1. Time zone (specify your region/city)
ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
hwclock --systohc

# 2. Localization (uncomment en_US.UTF-8 and ru_RU.UTF-8 in /etc/locale.gen)
nano /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

# 3. Hostname and administrator (root) password
echo "archlinux" > /etc/hostname
passwd

# 4. Create a regular user with sudo privileges (replace user with your username)
useradd -m -G wheel -s /bin/bash user
passwd user
EDITOR=nano visudo # Find and uncomment the line: %wheel ALL=(ALL:ALL) ALL

# 5. Enable automatic network service startup
systemctl enable NetworkManager

# 6. Install the GRUB bootloader (for UEFI)
pacman -S grub efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg

Exit chroot, unmount the partitions, and reboot the computer (remove the USB drive):

exit
umount -R /mnt
reboot

Part 2. Installing the Graphical Environment on a Clean System

After rebooting, you will be taken to a clean console (tty1). Log in using your regular user account (user).

1. Connecting to the Network and Updating the Package Database

If you are using Wi-Fi, connect via nmcli (or the pseudo-graphical menu nmtui):

nmcli device wifi connect "WiFi_Name" password "WiFi_Password"
sudo pacman -Syu

2. Installing Video Drivers for Your Hardware

Choose one of the appropriate options depending on the GPU configuration in your PC or laptop:

- AMD integrated or discrete graphics only
sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon
- Intel graphics only (integrated UHD/Iris or discrete Arc)
sudo pacman -S mesa xf86-video-intel vulkan-intel
  (Note: for modern Intel processors starting with the 10th generation, the xf86-video-intel package is optional — the built-in Xorg modesetting driver works more reliably).
- NVIDIA discrete graphics card only (desktop PC)
sudo pacman -S nvidia-dkms nvidia-utils
  (For RTX 2000 series GPUs and newer, you can use the open-source nvidia-open-dkms module instead of nvidia-dkms).
- Hybrid laptop graphics — AMD + NVIDIA (Optimus)
sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon nvidia-dkms nvidia-utils nvidia-prime
- Hybrid laptop graphics — Intel + NVIDIA (Optimus)
sudo pacman -S mesa vulkan-intel nvidia-dkms nvidia-utils nvidia-prime

Additional step for NVIDIA GPU owners only:

To avoid screen tearing and sleep-related issues, configure early module loading:

1. Open sudo nano /etc/mkinitcpio.conf and add the modules to MODULES=():
   - For AMD + NVIDIA: MODULES=(amdgpu nvidia nvidia_modeset nvidia_uvm nvidia_drm)
   - For Intel + NVIDIA: MODULES=(i915 nvidia nvidia_modeset nvidia_uvm nvidia_drm)
   - For NVIDIA only: MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
2. Open sudo nano /etc/default/grub and add the nvidia_drm.modeset=1 parameter to the GRUB_CMDLINE_LINUX_DEFAULT line.
3. Rebuild the kernel images and update the bootloader configuration:
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg

(On laptops with hybrid graphics, launch demanding applications on the discrete GPU using the prime-run prefix, for example: prime-run steam).

3. Installing Xorg, bspwm, sxhkd, and Additional Utilities

Install the environment and optional extras:

sudo pacman -S xorg-server xorg-xinit xorg-xrandr bspwm sxhkd alacritty rofi picom feh polybar ffmpeg gst-libav openvpn networkmanager-openvpn

4. Configuring bspwm, sxhkd, and Starting the X Session

Copy the example configuration files to the user's home directory:

mkdir -p ~/.config/{bspwm,sxhkd}
cp /usr/share/doc/bspwm/examples/bspwmrc ~/.config/bspwm/
cp /usr/share/doc/bspwm/examples/sxhkdrc ~/.config/sxhkd/
chmod +x ~/.config/bspwm/bspwmrc

1. Configure keyboard shortcuts (~/.config/sxhkd/sxhkdrc):
   Open the file (nano ~/.config/sxhkd/sxhkdrc) and, at the very beginning, replace the default terminal urxvt with alacritty, and set rofi as the application launcher:
# terminal (Super/Win + Enter)
super + Return
alacritty

# application launcher (Super/Win + Space)
super + @space
rofi -show drun
2. Check the autostart configuration in ~/.config/bspwm/bspwmrc:
   Open nano ~/.config/bspwm/bspwmrc and make sure the keyboard shortcut daemon (sxhkd &) is launched at the beginning of the file. You can also add the compositor to the autostart sequence there (picom &).
3. Create the graphical session startup file ~/.xinitrc:
nano ~/.xinitrc
   Insert the following lines and save the file:
#!/bin/sh
sxhkd &
exec bspwm

4. Starting the Desktop

If you installed NVIDIA drivers, reboot first (sudo reboot) so that the kernel parameters take effect. Log in to the console using your regular user account and start the graphical environment:

startx

Default keyboard shortcuts:

- Win + Enter — open the Alacritty terminal.
- Win + W — close the active window.
- Win + 1-9 — switch between workspaces.
- Win + Alt + Q — terminate the bspwm session and return to the console.

Below is a universal guide for installing Arch Linux, divided into a base console system (with NetworkManager and PulseAudio) and the subsequent installation of a graphical environment (bspwm + sxhkd) with options for any CPU and GPU configuration.

Part 1. Installing a Clean Base System of Arch Linux


1. Preparing BIOS / UEFI

Before booting from the installation USB flash drive, enter the BIOS (using the F2, Del, F10, or F12 keys depending on the manufacturer) and check three settings:
• Secure Boot: Disabled (the standard Arch ISO image is unsigned).
• Fast Boot: Disabled (fast boot can interfere with the initialization of the USB drive and devices).
• Storage Controller Mode (SATA / NVMe / VMD): select AHCI. On laptops (especially ASUS, Acer, Lenovo), Intel VMD or RAID mode is often enabled by default, which prevents the installer from detecting the drive.
Save your settings and boot from the USB flash drive via the Boot Menu (Esc, F8, F11, or F12).

2. Connecting to the Network and Partitioning the Disk

Once booted into the installer console (root@archiso ~ #):
1. Connect to the internet:
	• If using an Ethernet cable, the internet will work automatically.
	• If using Wi-Fi, connect via iwctl:bash
iwctl
# Inside the shell:
device list                         # Find your adapter name (usually wlan0)
station wlan0 scan                  # Scan for networks
station wlan0 get-networks          # List available networks
station wlan0 connect "WiFi_Name"   # Enter password
exit
Use code with caution.
Check your connection (ping -c 3 archlinux.org) and synchronize the system clock:bash
timedatectl set-ntp true
Use code with caution.
2. Partition the drive:
Find your drive's name using the lsblk command (for NVMe SSDs, it is usually /dev/nvme0n1; for SATA SSDs/HDDs, it is /dev/sda). Launch the partitioner:bash
cfdisk /dev/disk_name
Use code with caution.
Select the gpt partition table (for UEFI systems) and create 3 partitions (New -> size -> Type):
	• Partition 1 (Bootloader): 512M -> type EFI System.
	• Partition 2 (Swap): 4G–8G (or equal to RAM size if you need hibernation) -> type Linux swap.
	• Partition 3 (System): all remaining space -> type Linux filesystem.
Select Write (type yes) and exit (Quit).
3. Format and mount the partitions:
(Below is an example for NVMe; for SATA drives, the partitions will be named /dev/sda1, /dev/sda2, /dev/sda3):bash
mkfs.fat -F 32 /dev/nvme0n1p1
mkswap /dev/nvme0n1p2
swapon /dev/nvme0n1p2
mkfs.ext4 /dev/nvme0n1p3

mount /dev/nvme0n1p3 /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/boot
Use code with caution.

3. Installing the Kernel, Microcode, Network, and Audio

Choose the microcode package depending on your processor:
• For AMD processors — amd-ucode
• For Intel processors — intel-ucode
Install the base system, kernel, firmware, chosen microcode, NetworkManager, and PulseAudio:
bash
pacstrap -K /mnt base linux linux-headers linux-firmware amd-ucode base-devel nano git networkmanager pipewire pipewire-pulse pavucontrol
Use code with caution.
(Replace amd-ucode with intel-ucode if you have an Intel processor).
Generate the fstab file and enter the installed system:
bash
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt
Use code with caution.

4. Basic System Configuration and GRUB Bootloader

Perform the configuration inside arch-chroot:
bash
# 1. Time zone (specify your region/city)
ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
hwclock --systohc

# 2. Localization (in /etc/locale.gen uncomment en_US.UTF-8 and ru_RU.UTF-8)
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

# 5. Enable the network service at startup
systemctl enable NetworkManager

# 6. Install the GRUB bootloader (for UEFI)
pacman -S grub efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg
Use code with caution.
Exit chroot, unmount the partitions, and reboot the computer (remove the USB drive):
bash
exit
umount -R /mnt
reboot
Use code with caution.

Part 2. Installing a Graphical Environment from a Clean System

After rebooting, you will land in a clean console (tty1). Log in with your regular user (user).

1. Connecting to the Network and Updating the Package Database

If using Wi-Fi, connect via nmcli (or the text-based UI nmtui):
bash
nmcli device wifi connect "WiFi_Name" password "WiFi_Password"
sudo pacman -Syu
Use code with caution.

2. Installing Video Drivers for Your Hardware

Choose one of the matching options depending on the GPU configuration in your PC or laptop:
• Integrated or dedicated AMD graphics onlybash
sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon
Use code with caution.
• Intel graphics only (integrated UHD/Iris or dedicated Arc)bash
sudo pacman -S mesa xf86-video-intel vulkan-intel
Use code with caution.
(Note: for modern Intel processors starting from the 10th generation, you can skip the xf86-video-intel package — the modesetting driver built into Xorg works more reliably).
• Dedicated NVIDIA GPU only (desktop PC)bash
sudo pacman -S nvidia-dkms nvidia-utils
Use code with caution.
(For RTX 2000 series GPUs and newer, you can use the open-source kernel module nvidia-open-dkms instead of nvidia-dkms).
• Hybrid laptop graphics — AMD + NVIDIA (Optimus)bash
sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon nvidia-dkms nvidia-utils nvidia-prime
Use code with caution.
• Hybrid laptop graphics — Intel + NVIDIA (Optimus)bash
sudo pacman -S mesa vulkan-intel nvidia-dkms nvidia-utils nvidia-prime
Use code with caution.
Additional step for NVIDIA GPU owners only:
To avoid screen tearing and sleep/suspend issues, enable early module loading:
1. Open sudo nano /etc/mkinitcpio.conf and add the modules to MODULES=():
	• For AMD + NVIDIA: MODULES=(amdgpu nvidia nvidia_modeset nvidia_uvm nvidia_drm)
	• For Intel + NVIDIA: MODULES=(i915 nvidia nvidia_modeset nvidia_uvm nvidia_drm)
	• For NVIDIA only: MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
2. Open sudo nano /etc/default/grub and add the nvidia_drm.modeset=1 parameter to the GRUB_CMDLINE_LINUX_DEFAULT line.
3. Regenerate the kernel images and bootloader configuration:bash
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg
Use code with caution.
(On laptops with hybrid graphics, run heavy applications on the dedicated GPU using the prime-run prefix, for example: prime-run steam).

3. Installing Xorg, bspwm, sxhkd, and Additional Utilities

Install the environment and optional extras:
bash
sudo pacman -S xorg-server xorg-xinit xorg-xrandr bspwm sxhkd alacritty rofi picom feh polybar ffmpeg gst-libav openvpn networkmanager-openvpn
Use code with caution.

4. Configuring bspwm, sxhkd, and X Session Startup

Copy the configuration templates to your user's home directory:
bash
mkdir -p ~/.config/{bspwm,sxhkd}
cp /usr/share/doc/bspwm/examples/bspwmrc ~/.config/bspwm/
cp /usr/share/doc/bspwm/examples/sxhkdrc ~/.config/sxhkd/
chmod +x ~/.config/bspwm/bspwmrc
Use code with caution.
1. Configure hotkeys (~/.config/sxhkd/sxhkdrc):
Open the file (nano ~/.config/sxhkd/sxhkdrc) and at the very top, replace the default urxvt terminal with alacritty, and set rofi as the application launcher:text
# terminal (Super/Win + Enter)
super + Return
    alacritty

# application launcher (Super/Win + Space)
super + @space
    rofi -show drun
Use code with caution.
2. Check autostart in ~/.config/bspwm/bspwmrc:
Open nano ~/.config/bspwm/bspwmrc and ensure the hotkey daemon (sxhkd &) is launched at the beginning of the file. You can also add the compositor (picom &) there to run in the background.
3. Create the graphical startup file ~/.xinitrc:bash
nano ~/.xinitrc
Use code with caution.
Paste the following lines and save:bash
#!/bin/sh
sxhkd &
exec bspwm
Use code with caution.

5. Launching the Desktop

If you installed NVIDIA drivers, reboot first (sudo reboot) so the kernel parameters take effect. Log in with your user in the console and start the graphical environment:
bash
startx
Use code with caution.
Basic default keybindings:
• Win + Enter — open the Alacritty terminal.
• Win + W — close the active window.
• Win + 1–9 — switch workspaces.
• Win + Alt + Q — exit the bspwm session and return to the console.

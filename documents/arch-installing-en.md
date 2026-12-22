Below is a universal guide to installing Arch Linux, divided into two parts: setting up a minimal base system (with NetworkManager and audio support via PipeWire) and subsequently installing a graphical environment (bspwm + sxhkd), with different configurations for various CPU and GPU setups.

Part 1. Installing a Clean Arch Linux Base System
1. BIOS / UEFI Preparation

Before booting from the installation USB drive, enter your BIOS/UEFI settings (usually by pressing F2, Del, F10, or F12, depending on the manufacturer) and check the following three settings:

Secure Boot: Disabled (the standard Arch Linux ISO image is not signed).
Fast Boot: Disabled (fast boot may interfere with USB drive and hardware initialization).
Storage controller mode (SATA / NVMe / VMD): Select AHCI. On laptops (especially ASUS, Acer, and Lenovo models), Intel VMD or RAID mode is often enabled by default, which may prevent the installer from detecting your storage drive.

Save the settings and boot from the USB drive using the Boot Menu (usually Esc, F8, F11, or F12).

2. Connecting to the Internet and Partitioning the Drive

After booting into the installation environment (root@archiso ~ #):

1. Connect to the internet
If you are using an Ethernet cable, the internet connection should work automatically.
If you are using Wi-Fi, connect using iwctl:
bash
iwctl

# Inside the iwctl shell:
device list                     # Find your wireless adapter (usually wlan0)
station wlan0 scan              # Scan for available networks
station wlan0 get-networks      # List available networks
station wlan0 connect "WiFi_Name"  # Enter your Wi-Fi password
exit


Check your connection:

bash
ping -c 3 archlinux.org


Synchronize the system clock:

bash
timedatectl set-ntp true

2. Partition your storage drive

Identify your drive using:

bash
lsblk


For reference:

NVMe SSD: usually /dev/nvme0n1
SATA SSD/HDD: usually /dev/sda

Launch the partition editor:

bash
cfdisk /dev/your_drive


Select the GPT partition table (for UEFI systems) and create three partitions (New -> size -> Type):

Partition 1 (EFI Boot): 512M -> type EFI System.
Partition 2 (Swap): 4G–8G (or an amount based on your RAM capacity if you plan to use hibernation) -> type Linux swap.
Partition 3 (Root): All remaining space -> type Linux filesystem.

Select Write, type yes to confirm, and exit using Quit.

3. Format and mount the partitions

(The following example is for an NVMe drive. For SATA drives, the partitions will be named /dev/sda1, /dev/sda2, and /dev/sda3.)

bash
mkfs.fat -F 32 /dev/nvme0n1p1
mkswap /dev/nvme0n1p2
swapon /dev/nvme0n1p2
mkfs.ext4 /dev/nvme0n1p3

mount /dev/nvme0n1p3 /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/boot

3. Installing the Kernel, CPU Microcode, Networking, and Audio

Choose the CPU microcode package according to your processor:

AMD processors: amd-ucode
Intel processors: intel-ucode

Install the base system, kernel, kernel headers, firmware, the appropriate CPU microcode, NetworkManager, and audio packages:

bash
pacstrap -K /mnt base linux linux-headers linux-firmware amd-ucode base-devel nano git networkmanager pipewire pipewire-pulse pavucontrol


(Replace amd-ucode with intel-ucode if you have an Intel processor.)

Generate the filesystem table and enter your newly installed system:

bash
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt

4. Basic System Configuration and GRUB Bootloader Installation

Perform the following configuration steps inside arch-chroot:

bash
# 1. Set the time zone (replace with your region/city)
ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
hwclock --systohc

# 2. Configure localization
# Uncomment en_US.UTF-8 and ru_RU.UTF-8 in /etc/locale.gen
nano /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

# 3. Set the hostname and root password
echo "archlinux" > /etc/hostname
passwd

# 4. Create a regular user with sudo privileges
# Replace "user" with your desired username
useradd -m -G wheel -s /bin/bash user
passwd user

# Find and uncomment the following line:
EDITOR=nano visudo
# %wheel ALL=(ALL:ALL) ALL

# 5. Enable the network service
systemctl enable NetworkManager

# 6. Install the GRUB bootloader (for UEFI systems)
pacman -S grub efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg


Exit chroot, unmount the partitions, and reboot your computer (remove the USB drive):

bash
exit
umount -R /mnt
reboot

Part 2. Installing the Graphical Environment on a Clean System

After rebooting, you will be greeted by a clean console (tty1). Log in using your regular user account (user).

1. Connecting to the Internet and Updating the Package Database

If you are using Wi-Fi, connect using nmcli (or the interactive terminal interface nmtui):

bash
nmcli device wifi connect "WiFi_Name" password "WiFi_Password"
sudo pacman -Syu

2. Installing Graphics Drivers for Your Hardware

Choose one of the appropriate configurations based on the graphics hardware installed in your desktop PC or laptop.

AMD graphics only (integrated or discrete GPU)
bash
sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon

Intel graphics only (integrated UHD/Iris or discrete Arc GPU)
bash
sudo pacman -S mesa xf86-video

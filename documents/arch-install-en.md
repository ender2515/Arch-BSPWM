Below is a **universal guide for installing Arch Linux**, divided into a base console system (with `NetworkManager` and `PulseAudio`) and the subsequent installation of a graphical environment (`bspwm` + `sxhkd`) with options for any CPU and GPU configuration.

---

Part 1. Installing a Clean Base Arch Linux System

1. Preparing BIOS / UEFI

Before booting from the installation USB drive, enter BIOS (`F2`, `Del`, `F10` or `F12` keys depending on the manufacturer) and check three parameters:

- **Secure Boot:** `Disabled` (the standard Arch ISO image is not signed).
- **Fast Boot:** `Disabled` (fast boot can interfere with initializing the USB drive and devices).
- **Storage Controller Mode (SATA / NVMe / VMD):** select **AHCI**. On laptops (especially ASUS, Acer, Lenovo), `Intel VMD` or `RAID` mode is often enabled, causing the installer not to see the drive.

Save your settings and boot from the USB drive via the Boot Menu (`Esc`, `F8`, `F11` or `F12`).

2. Connecting to the Network and Partitioning the Disk

After booting into the installer console (`root@archiso ~ #`):

1. **Connect to the internet:**
 
 - If using a cable (Ethernet), the internet will work automatically.
 - If using **Wi-Fi**, connect via `iwctl`:
 
 
 
 ```
 iwctl
 # Inside the shell:
 device list # Find your adapter name (usually wlan0)
 station wlan0 scan # Scan for networks
 station wlan0 get-networks # List available networks
 station wlan0 connect "WiFi_Name" # Enter password
 exit
 ```
 
 
 
 
 Check the connection (`ping -c 3 archlinux.org`) and synchronize the clock:
 
 
 
 ```
 timedatectl set-ntp true
 ```
 
 
 
2. **Partition the drive:** 
 Find your disk name using the `lsblk` command (for NVMe SSDs it is usually `/dev/nvme0n1`, for SATA SSDs/HDDs — `/dev/sda`). Launch the partitioner:
 
 
 
 ```
 cfdisk /dev/disk_name
 ```
 
 
 
 Select the **gpt** partition scheme (for UEFI systems) and create 3 partitions (`New` -> size -> `Type`):
 
 - **Partition 1 (Bootloader):** `512M` -> type `EFI System`.
 - **Partition 2 (Swap space):** `4G`–`8G` (or matching RAM size if hibernation is needed) -> type `Linux swap`.
 - **Partition 3 (System):** all remaining space -> type `Linux filesystem`.
 
 Select **Write** (type `yes`) and exit (**Quit**).
3. **Format and mount the partitions:** 
 _(Below is an example for NVMe; for SATA drives, the partitions will be named `/dev/sda1`, `/dev/sda2`, `/dev/sda3`)_:
 
 
 
 ```
 mkfs.fat -F 32 /dev/nvme0n1p1
 mkswap /dev/nvme0n1p2
 swapon /dev/nvme0n1p2
 mkfs.ext4 /dev/nvme0n1p3
 
 mount /dev/nvme0n1p3 /mnt
 mount --mkdir /dev/nvme0n1p1 /mnt/boot
 ```
 
 
 

4. Installing the Kernel, Microcode, Network, and Audio

Choose the microcode package depending on your processor:

- For **AMD** processors — `amd-ucode`
- For **Intel** processors — `intel-ucode`

Install the base system, kernel, firmware, selected microcode, `NetworkManager` and `PulseAudio`:



```
pacstrap -K /mnt base linux linux-headers linux-firmware amd-ucode base-devel nano git networkmanager pipewire pipewire-pulse pavucontrol
```



_(Replace `amd-ucode` with `intel-ucode` if you have an Intel processor)._

Generate the partition table and enter the installed system:



```
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt
```



4. Basic System Configuration and GRUB Bootloader

Perform the configuration inside `arch-chroot`:



```
# 1. Timezone (specify your region/city)
ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
hwclock --systohc

# 2. Localization (in /etc/locale.gen, uncomment en_US.UTF-8 and ru_RU.UTF-8)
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
```



Exit `chroot`, unmount the partitions and reboot the computer (remove the USB drive):



```
exit
umount -R /mnt
reboot
```



---

Part 2. Installing the Graphical Environment from a Clean System

After rebooting, you will land in a clean console (`tty1`). Log in as your regular user (`user`).

1. Connecting to the Network and Updating the Package Database

If using Wi-Fi, connect via `nmcli` (or the pseudo-graphical menu `nmtui`):



```
nmcli device wifi connect "WiFi_Name" password "WiFi_Password"
sudo pacman -Syu
```



2. Installing Video Drivers for Your Hardware

Choose **one of the matching options** depending on the graphics card configuration in your PC or laptop:

- **Integrated or discrete AMD graphics only**
 
 
 
 ```
 sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon
 ```
 
 
 
- **Intel graphics only (integrated UHD/Iris or discrete Arc)**
 
 
 
 ```
 sudo pacman -S mesa xf86-video-intel vulkan-intel
 ```
 
 
 
 _(Note: for modern Intel processors starting from the 10th generation, you can skip installing `xf86-video-intel` — the built-in Xorg `modesetting` driver works more reliably)._
- **Discrete NVIDIA graphics card only (desktop PC)**
 
 
 
 ```
 sudo pacman -S nvidia-dkms nvidia-utils
 ```
 
 
 
 _(For RTX 2000 series GPUs and newer, you can use the open module `nvidia-open-dkms` instead of `nvidia-dkms`)._
- **Hybrid graphics on a laptop — AMD + NVIDIA (Optimus)**
 
 
 
 ```
 sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon nvidia-dkms nvidia-utils nvidia-prime
 ```
 
 
 
- **Hybrid graphics on a laptop — Intel + NVIDIA (Optimus)**
 
 
 
 ```
 sudo pacman -S mesa vulkan-intel nvidia-dkms nvidia-utils nvidia-prime
 ```
 
 
 

**Additional step for NVIDIA GPU owners only:** 
To avoid screen tearing and sleep issues, configure early module loading:

1. Open `sudo nano /etc/mkinitcpio.conf` and add the modules to `MODULES=()`:
 - For AMD + NVIDIA: `MODULES=(amdgpu nvidia nvidia_modeset nvidia_uvm nvidia_drm)`
 - For Intel + NVIDIA: `MODULES=(i915 nvidia nvidia_modeset nvidia_uvm nvidia_drm)`
 - For NVIDIA only: `MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)`
2. Open `sudo nano /etc/default/grub` and add the `nvidia_drm.modeset=1` parameter to the `GRUB_CMDLINE_LINUX_DEFAULT` line.
3. Regenerate the kernel images and bootloader configuration:
 
 
 
 ```
 sudo mkinitcpio -P
 sudo grub-mkconfig -o /boot/grub/grub.cfg
 ```
 
 
 

_(On laptops with hybrid graphics, run heavy applications on the discrete GPU using the `prime-run` prefix, for example: `prime-run steam`)._

3. Installing Xorg, bspwm, sxhkd, and Additional Utilities
install the environment and extras (optional):
```
sudo pacman -S xorg-server xorg-xinit xorg-xrandr bspwm sxhkd alacritty rofi picom feh polybar ffmpeg gst-libav openvpn networkmanager-openvpn
```



4. Configuring bspwm, sxhkd, and Starting the X Session

Copy the configuration templates to your user's home directory:



```
mkdir -p ~/.config/{bspwm,sxhkd}
cp /usr/share/doc/bspwm/examples/bspwmrc ~/.config/bspwm/
cp /usr/share/doc/bspwm/examples/sxhkdrc ~/.config/sxhkd/
chmod +x ~/.config/bspwm/bspwmrc
```



1. **Configure hotkeys (`~/.config/sxhkd/sxhkdrc`):** 
 Open the file (`nano ~/.config/sxhkd/sxhkdrc`) and at the very top replace the default terminal `urxvt` with `alacritty`, and set `rofi` for the application launcher:
 
 text
 
 ```
 # terminal (Super/Win + Enter)
 super + Return
 alacritty
 
 # application launcher (Super/Win + Space)
 super + @space
 rofi -show drun
 ```
 
 
 
2. **Check autostart in `~/.config/bspwm/bspwmrc`:** 
 Open `nano ~/.config/bspwm/bspwmrc` and make sure the hotkey daemon (`sxhkd &`) starts at the beginning of the file. You can also add the compositor (`picom &`) there to run in the background.
3. **Create the graphics startup file `~/.xinitrc`:**
 
 
 
 ```
 nano ~/.xinitrc
 ```
 
 
 
 Paste the following lines and save:
 
 
 
 ```
 #!/bin/sh
 sxhkd &
 exec bspwm
 ```
 
 
 

4. Starting the Desktop

If you installed NVIDIA drivers, reboot first (`sudo reboot`) so the kernel parameters take effect. Log in as your user in the console and start the graphical environment:



```
startx
```



**Main default keyboard shortcuts:**

- **Win + Enter** — open the Alacritty terminal.
- **Win + W** — close the active window.
- **Win + 1-9** — switch workspaces. 
- **Win + Alt + Q** — end the `bspwm` session and return to the console.
Below is a universal guide for installing Arch Linux, divided into a base console system (with NetworkManager and PulseAudio) and the subsequent installation of a graphical environment (bspwm + sxhkd), featuring options for any CPU and GPU configuration.
Part 1. Installing a Clean Base Arch Linux System
1. Preparing BIOS / UEFI
Before booting from the installation USB drive, enter BIOS (F2, Del, F10, or F12 keys depending on the manufacturer) and check three parameters:
• Secure Boot: Disabled (the standard Arch ISO image is not signed).
• Fast Boot: Disabled (fast boot can interfere with initializing the USB drive and devices).
• Storage Controller Mode (SATA / NVMe / VMD): select AHCI. On laptops (especially ASUS, Acer, Lenovo), Intel VMD or RAID mode is often enabled, causing the installer not to see the drive.
Save your settings and boot from the USB drive via the Boot Menu (Esc, F8, F11, or F12).
2. Connecting to the Network and Partitioning the Disk
After booting into the installer console (root@archiso ~ #):
1. Connect to the internet:
• If using a cable (Ethernet), the internet will work automatically.
• If using Wi-Fi, connect via iwctl:
iwctl
# Inside the shell:
device list # Find your adapter name (usually wlan0)
station wlan0 scan # Scan for networks
station wlan0 get-networks # List available networks
station wlan0 connect "WiFi_Name" # Enter password
exit
Check the connection (ping -c 3 archlinux.org) and synchronize the clock:
timedatectl set-ntp true
2. Partition the drive:
Find your disk name using the lsblk command (for NVMe SSDs it is usually /dev/nvme0n1, for SATA SSDs/HDDs — /dev/sda). Launch the partitioner:
cfdisk /dev/disk_name
Select the gpt partition scheme (for UEFI systems) and create 3 partitions (New -> size -> Type):
• Partition 1 (Bootloader): 512M -> type EFI System.
• Partition 2 (Swap space): 4G–8G (or matching RAM size if hibernation is needed) -> type Linux swap.
• Partition 3 (System): all remaining space -> type Linux filesystem.
Select Write (type yes) and exit (Quit).
3. Format and mount the partitions:
(Below is an example for NVMe; for SATA drives, the partitions will be named /dev/sda1, /dev/sda2, /dev/sda3):
mkfs.fat -F 32 /dev/nvme0n1p1
mkswap /dev/nvme0n1p2
swapon /dev/nvme0n1p2
mkfs.ext4 /dev/nvme0n1p3

mount /dev/nvme0n1p3 /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/boot
4. Installing the Kernel, Microcode, Network, and Audio
Choose the microcode package depending on your processor:
• For AMD processors — amd-ucode
• For Intel processors — intel-ucode
Install the base system, kernel, firmware, selected microcode, NetworkManager, and PulseAudio:
pacstrap -K /mnt base linux linux-headers linux-firmware amd-ucode base-devel nano git networkmanager pipewire pipewire-pulse pavucontrol
(Replace amd-ucode with intel-ucode if you have an Intel processor).
Generate the partition table and enter the installed system:
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt
4. Basic System Configuration and GRUB Bootloader
Perform the configuration inside arch-chroot:
# 1. Timezone (specify your region/city)
ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
hwclock --systohc

# 2. Localization (in /etc/locale.gen, uncomment en_US.UTF-8 and ru_RU.UTF-8)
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
Exit chroot, unmount the partitions, and reboot the computer (remove the USB drive):
exit
umount -R /mnt
reboot
Part 2. Installing the Graphical Environment from a Clean System
After rebooting, you will land in a clean console (tty1). Log in as your regular user (user).
1. Connecting to the Network and Updating the Package Database
If using Wi-Fi, connect via nmcli (or the pseudo-graphical menu nmtui):
nmcli device wifi connect "WiFi_Name" password "WiFi_Password"
sudo pacman -Syu
2. Installing Video Drivers for Your Hardware
Choose one of the matching options depending on the graphics card configuration in your PC or laptop:
• Integrated or discrete AMD graphics only
sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon
• Intel graphics only (integrated UHD/Iris or discrete Arc)
sudo pacman -S mesa xf86-video-intel vulkan-intel
(Note: for modern Intel processors starting from the 10th generation, you can skip installing xf86-video-intel — the built-in Xorg modesetting driver works more reliably).
• Discrete NVIDIA graphics card only (desktop PC)
sudo pacman -S nvidia-dkms nvidia-utils
(For RTX 2000 series GPUs and newer, you can use the open module nvidia-open-dkms instead of nvidia-dkms).
• Hybrid graphics on a laptop — AMD + NVIDIA (Optimus)
sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon nvidia-dkms nvidia-utils nvidia-prime
• Hybrid graphics on a laptop — Intel + NVIDIA (Optimus)
sudo pacman -S mesa vulkan-intel nvidia-dkms nvidia-utils nvidia-prime
Additional step for NVIDIA GPU owners only:
To avoid screen tearing and sleep issues, configure early module loading:
1. Open sudo nano /etc/mkinitcpio.conf and add the modules to MODULES=():
• For AMD + NVIDIA: MODULES=(amdgpu nvidia nvidia_modeset nvidia_uvm nvidia_drm)
• For Intel + NVIDIA: MODULES=(i915 nvidia nvidia_modeset nvidia_uvm nvidia_drm)
• For NVIDIA only: MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
2. Open sudo nano /etc/default/grub and add the nvidia_drm.modeset=1 parameter to the GRUB_CMDLINE_LINUX_DEFAULT line.
3. Regenerate the kernel images and bootloader configuration:
sudo mkinitcpio -P
sudo grub-mkconfig -o /boot/grub/grub.cfg
(On laptops with hybrid graphics, run heavy applications on the discrete GPU using the prime-run prefix, for example: prime-run steam).
3. Installing Xorg, bspwm, sxhkd, and Additional Utilities
install the environment and extras (optional):
sudo pacman -S xorg-server xorg-xinit xorg-xrandr bspwm sxhkd alacritty rofi picom feh polybar ffmpeg gst-libav openvpn networkmanager-openvpn
4. Configuring bspwm, sxhkd, and Starting the X Session
Copy the configuration templates to your user's home directory:
mkdir -p ~/.config/{bspwm,sxhkd}
cp /usr/share/doc/bspwm/examples/bspwmrc ~/.config/bspwm/
cp /usr/share/doc/bspwm/examples/sxhkdrc ~/.config/sxhkd/
chmod +x ~/.config/bspwm/bspwmrc
1. Configure hotkeys (~/.config/sxhkd/sxhkdrc):
Open the file (nano ~/.config/sxhkd/sxhkdrc) and at the very top replace the default terminal urxvt with alacritty, and set rofi for the application launcher:
text
# terminal (Super/Win + Enter)
super + Return
alacritty

# application launcher (Super/Win + Space)
super + @space
rofi -show drun
2. Check autostart in ~/.config/bspwm/bspwmrc:
Open nano ~/.config/bspwm/bspwmrc and make sure the hotkey daemon (sxhkd &) starts at the beginning of the file. You can also add the compositor (picom &) there to run in the background.
3. Create the graphics startup file ~/.xinitrc:
nano ~/.xinitrc
Paste the following lines and save:
#!/bin/sh
sxhkd &
exec bspwm
4. Starting the Desktop
If you installed NVIDIA drivers, reboot first (sudo reboot) so the kernel parameters take effect. Log in as your user in the console and start the graphical environment:
startx
Main default keyboard shortcuts:
• Win + Enter — open the Alacritty terminal.
• Win + W — close the active window.
• Win + 1-9 — switch workspaces.
• Win + Alt + Q — end the bspwm session and return to the console.

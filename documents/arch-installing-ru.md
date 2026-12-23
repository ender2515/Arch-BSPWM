Ниже представлена **универсальная инструкция по установке Arch Linux** с разделением на базовую консольную систему (с `NetworkManager` и `PulseAudio`) и последующую установку графического окружения (`bspwm` + `sxhkd`) с вариантами под любую конфигурацию процессоров и видеокарт.

---

Часть 1. Установка чистой базовой системы Arch Linux

1. Подготовка BIOS / UEFI

Перед загрузкой с установочной флешки зайдите в BIOS (клавиши `F2`, `Del`, `F10` или `F12` в зависимости от производителя) и проверьте три параметра:

- **Secure Boot:** `Disabled` (стандартный ISO-образ Arch не подписан).
- **Fast Boot:** `Disabled` (ускоренная загрузка может мешать инициализации флешки и устройств).
- **Режим контроллера дисков (SATA / NVMe / VMD):** выберите **AHCI**. На ноутбуках (особенно ASUS, Acer, Lenovo) часто включён режим `Intel VMD` или `RAID`, из-за которого установщик не увидит накопитель.

Сохраните настройки и загрузитесь с флешки через Boot Menu (`Esc`, `F8`, `F11` или `F12`).

2. Подключение к сети и разметка диска

После загрузки в консоль установщика (`root@archiso ~ #`):

1. **Подключитесь к интернету:**
    
    - Если используется кабель (Ethernet), интернет заработает автоматически.
    - Если используется **Wi-Fi**, подключитесь через `iwctl`:
        
        
        
        ```
        iwctl
        # Внутри оболочки:
        device list                         # Узнайте имя адаптера (обычно wlan0)
        station wlan0 scan                  # Сканирование сетей
        station wlan0 get-networks          # Список доступных сетей
        station wlan0 connect "Имя_WiFi"    # Введите пароль
        exit
        ```
        
        
        
    
    Проверьте связь (`ping -c 3 archlinux.org`) и синхронизируйте время:
    
    
    
    ```
    timedatectl set-ntp true
    ```
    
    
    
2. **Разметьте накопитель:**  
    Узнайте имя вашего диска командой `lsblk` (для NVMe SSD это обычно `/dev/nvme0n1`, для SATA SSD/HDD — `/dev/sda`). Запустите разметчик:
    
    
    
    ```
    cfdisk /dev/имя_диска
    ```
    
    
    
    Выберите схему разделов **gpt** (для систем с UEFI) и создайте 3 раздела (`New` -> размер -> `Type`):
    
    - **Раздел 1 (Загрузчик):** `512M` -> тип `EFI System`.
    - **Раздел 2 (Файл подкачки):** `4G`–`8G` (или по объёму ОЗУ, если нужна гибернация) -> тип `Linux swap`.
    - **Раздел 3 (Система):** всё оставшееся место -> тип `Linux filesystem`.
    
    Выберите **Write** (введите `yes`) и выйдите (**Quit**).
3. **Отформатируйте и примонтируйте разделы:**  
    _(Ниже пример для NVMe; для SATA-дисков разделы будут называться `/dev/sda1`, `/dev/sda2`, `/dev/sda3`)_:
    
    
    
    ```
    mkfs.fat -F 32 /dev/nvme0n1p1
    mkswap /dev/nvme0n1p2
    swapon /dev/nvme0n1p2
    mkfs.ext4 /dev/nvme0n1p3
    
    mount /dev/nvme0n1p3 /mnt
    mount --mkdir /dev/nvme0n1p1 /mnt/boot
    ```
    
    
    

4. Установка ядра, микрокода, сети и звука
Настройте зеркала
```
reflector --country Russia,Germany,Belarus --protocol https --latest 15 --sort rate --save /etc/pacman.d/mirrorlist
```
Выберите пакет микрокода в зависимости от вашего процессора:

- Для процессоров **AMD** — `amd-ucode`
- Для процессоров **Intel** — `intel-ucode`

Установите базовую систему, ядро, прошивки, выбранный микрокод, `NetworkManager` и `PipeWire`:



```
pacstrap -K /mnt base linux linux-headers linux-firmware amd-ucode base-devel nano git networkmanager pipewire pipewire-pulse pipewire-alsa wireplumber pavucontrol
```



_(Замените `amd-ucode` на `intel-ucode`, если у вас процессор Intel)._

Сгенерируйте таблицу разделов и войдите в установленную систему:



```
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt
```



4. Базовая настройка системы и загрузчика GRUB

Выполните конфигурацию внутри `arch-chroot`:



```
# 1. Часовой пояс. Укажите свой регион/город (полный список регионов и городов в zoneinfo_cities.txt) 
ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
hwclock --systohc

# 2. Локализация (в файле /etc/locale.gen раскомментируйте en_US.UTF-8 и ru_RU.UTF-8)
nano /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

# 3. Имя хоста и пароль администратора (root)
echo "archlinux" > /etc/hostname
passwd

# 4. Создание обычного пользователя с правами sudo (замените user на свой логин)
useradd -m -G wheel -s /bin/bash user
passwd user
EDITOR=nano visudo # Найдите и раскомментируйте строку: %wheel ALL=(ALL:ALL) ALL

# 5. Автозапуск службы сети
systemctl enable NetworkManager

# 6. Установка загрузчика GRUB (для UEFI)
pacman -S grub efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg
```



Выйдите из `chroot`, размонтируйте разделы и перезагрузите компьютер (извлеките флешку):



```
exit
umount -R /mnt
reboot
```



---

Часть 2. Установка графического окружения из чистой системы

После перезагрузки вы попадёте в чистую консоль (`tty1`). Войдите под своим обычным пользователем (`user`).

1. Подключение к сети и обновление базы пакетов

Если используете Wi-Fi, подключитесь через `nmcli` (или псевдографическое меню `nmtui`):



```
nmcli device wifi connect "Имя_WiFi" password "Пароль_от_WiFi"
sudo pacman -Syu
```



2. Установка видеодрайверов под ваше железо

Выберите **один из подходящих вариантов** в зависимости от конфигурации видеокарт в вашем ПК или ноутбуке:

- **Только встроенная или дискретная графика AMD**
    
    
    
    ```
    sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon
    ```
    
    
    
- **Только графика Intel (встроенная UHD/Iris или дискретная Arc)**
    
    
    
    ```
    sudo pacman -S mesa xf86-video-intel vulkan-intel
    ```
    
    
    
    _(Примечание: для современных процессоров Intel начиная с 10-го поколения пакет `xf86-video-intel` можно не ставить — встроенный в Xorg драйвер `modesetting` работает стабильнее)._
- **Только дискретная видеокарта NVIDIA (настольный ПК)**
    
    
    
    ```
    sudo pacman -S nvidia-dkms nvidia-utils
    ```
    
    
    
    _(Для видеокарт линейки RTX 2000 и новее можно использовать открытый модуль `nvidia-open-dkms` вместо `nvidia-dkms`)._
- **Гибридная графика в ноутбуке — AMD + NVIDIA (Optimus)**
    
    
    
    ```
    sudo pacman -S mesa xf86-video-amdgpu vulkan-radeon nvidia-dkms nvidia-utils nvidia-prime
    ```
    
    
    
- **Гибридная графика в ноутбуке — Intel + NVIDIA (Optimus)**
    
    
    
    ```
    sudo pacman -S mesa vulkan-intel nvidia-dkms nvidia-utils nvidia-prime
    ```
    
    
    

**Дополнительный шаг только для владельцев видеокарт NVIDIA:**  
Чтобы избежать разрывов экрана и проблем со сном, пропишите раннюю загрузку модулей:

1. Откройте `sudo nano /etc/mkinitcpio.conf` и впишите модули в `MODULES=()`:
    - Для AMD + NVIDIA: `MODULES=(amdgpu nvidia nvidia_modeset nvidia_uvm nvidia_drm)`
    - Для Intel + NVIDIA: `MODULES=(i915 nvidia nvidia_modeset nvidia_uvm nvidia_drm)`
    - Только для NVIDIA: `MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)`
2. Откройте `sudo nano /etc/default/grub` и в строку `GRUB_CMDLINE_LINUX_DEFAULT` добавьте параметр `nvidia_drm.modeset=1`.
3. Обновите образы ядра и конфигурацию загрузчика:
    
    
    
    ```
    sudo mkinitcpio -P
    sudo grub-mkconfig -o /boot/grub/grub.cfg
    ```
    
    
    

_(На ноутбуках с гибридной графикой запускайте тяжелые программы на дискретной карте через префикс `prime-run`, например: `prime-run steam`)._

3. Установка Xorg, bspwm, sxhkd и дополнительных утилит
установите окружение и дополнения (по желанию):
```
sudo pacman -S xorg-server xorg-xinit xorg-xrandr bspwm sxhkd alacritty rofi picom feh polybar ffmpeg gst-libav openvpn networkmanager-openvpn dunst noto-fonts ttf-jetbrains-mono-nerd
```



4. Настройка bspwm, sxhkd и запуска X-сессии

Скопируйте шаблоны конфигураций в домашний каталог пользователя:



```
mkdir -p ~/.config/{bspwm,sxhkd}
cp /usr/share/doc/bspwm/examples/bspwmrc ~/.config/bspwm/
cp /usr/share/doc/bspwm/examples/sxhkdrc ~/.config/sxhkd/
chmod +x ~/.config/bspwm/bspwmrc
```



1. **Настройте горячие клавиши (`~/.config/sxhkd/sxhkdrc`):**  
    Откройте файл (`nano ~/.config/sxhkd/sxhkdrc`) и в самом начале замените стандартный терминал `urxvt` на `alacritty`, а для меню программ укажите `rofi`:
    
    text
    
    ```
    # терминал (Super/Win + Enter)
    super + Return
        alacritty
    
    # меню программ (Super/Win + Пробел)
    super + @space
        rofi -show drun
    ```
    
    
    
2. **Проверьте автозапуск в `~/.config/bspwm/bspwmrc`:**  
    Откройте `nano ~/.config/bspwm/bspwmrc` и убедитесь, что в начале файла запускается демон клавиш (`sxhkd &`). Туда же можно добавить фоновый запуск композитора (`picom &`).
3. **Создайте файл запуска графики `~/.xinitrc`:**
    
    
    
    ```
    nano ~/.xinitrc
    ```
    
    
    
    Вставьте следующие строки и сохраните:
    
    
    
    ```
    #!/bin/sh
    sxhkd &
    exec bspwm
    ```
    
    
    

4. Запуск рабочего стола

Если вы устанавливали драйверы NVIDIA, сначала выполните перезагрузку (`sudo reboot`), чтобы применились параметры ядра. Войдите под своим пользователем в консоль и запустите графику:



```
startx
```



**Основные комбинации клавиш по умолчанию:**

- **Win + Enter** — открыть терминал Alacritty.
- **Win + W** — закрыть активное окно.
- **Win + 1-9** — переключение рабочих столов. 
- **Win + Alt + Q** — завершить сессию `bspwm` и вернуться в консоль.

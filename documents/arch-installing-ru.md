# Данный документ содержит инструкцию по установке Arch Linux с дополнениями и BSPWM
##### Примечание: документ составлен на основе инструкции на сайте https://wiki.archlinux.org/title/Installation_guide_(Русский). лучше сверять с актуальной на сайте

### 1. Перед установкой (желательно)
#### 1.1. Загрузка установочного образа
Перейдите на [страницу загрузок](https://archlinux.org/download/) и, в зависимости от желаемого способа загрузки live-системы, скачайте ISO-файл или netboot-образ, а также соответствующую подпись PGP.
#### 1.2. Проверка подписи
Рекомендуется проверять подпись образа перед его использованием.
Скачайте _ISO PGP signature_ со страницы [https://archlinux.org/download/#checksums](https://archlinux.org/download/#checksums) в каталог с образом и выполните проверку с помощью указанных там команд.

Также можно проверить подпись из установленного Arch Linux:
`pacman-key -v archlinux-_версия_-x86_64.iso.sig

#### 1.3. Подготовка установочного носителя
Загрузиться с ISO-образа на машине, на которой будет проводиться установка, можно с помощью [USB-накопителя](https://wiki.archlinux.org/title/USB_flash_installation_medium_\(%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9\) "USB flash installation medium (Русский)"), [оптического диска](https://wiki.archlinux.org/title/Optical_disc_drive#Burning "Optical disc drive") или сети (при помощи [PXE](https://wiki.archlinux.org/title/Preboot_Execution_Environment_\(%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9\) "Preboot Execution Environment (Русский)")) — инструкции для подготовки установочного носителя описаны в соответствующих статьях.

Подготовка Netboot-образа описана в разделе [Netboot#Boot from a USB flash drive](https://wiki.archlinux.org/title/Netboot#Boot_from_a_USB_flash_drive "Netboot").

#### 1.4. Загрузка live-окружения
Установочные образы Arch Linux не поддерживают Secure Boot, в связи с чем необходимо [отключить](https://wiki.archlinux.org/title/Unified_Extensible_Firmware_Interface/Secure_Boot#Disabling_Secure_Boot "Unified Extensible Firmware Interface/Secure Boot") данную функцию перед загрузкой. Однако при желании возможно настроить [Secure Boot](https://wiki.archlinux.org/title/Secure_Boot "Secure Boot") после завершения установки Arch Linux.
1. Загрузите компьютер с установочного носителя с Arch Linux. Для выбора загрузочного устройства обычно при включении компьютера нажимается специальная клавиша (иногда она указывается на заставке) во время фазы [POST](https://en.wikipedia.org/wiki/ru:POST_\(%D0%B0%D0%BF%D0%BF%D0%B0%D1%80%D0%B0%D1%82%D0%BD%D0%BE%D0%B5_%D0%BE%D0%B1%D0%B5%D1%81%D0%BF%D0%B5%D1%87%D0%B5%D0%BD%D0%B8%D0%B5\) "wikipedia:ru:POST (аппаратное обеспечение)"). Обратитесь к руководству вашей материнской платы для получения более подробных инструкций.
2. Когда появится меню установочного носителя:
    - если вы используете ISO-образ, выберите _Arch Linux install medium_ и нажмите `Enter` для входа в установочное окружение;
    - если вы используете Netboot-образ, выберите географически близкое к вам зеркало в меню _Mirror_, затем выберите _Boot Arch Linux_ и нажмите `Enter`
3. После загрузки вы попадёте в первую [виртуальную консоль](https://en.wikipedia.org/wiki/ru:Linux-%D0%BA%D0%BE%D0%BD%D1%81%D0%BE%D0%BB%D1%8C "wikipedia:ru:Linux-консоль") как пользователь root и увидите приглашение командной оболочки [Zsh](https://wiki.archlinux.org/title/Zsh_\(%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9\) "Zsh (Русский)").
#### 1.5. Установка раскладки клавиатуры и шрифта

По умолчанию используется [раскладка консоли](https://wiki.archlinux.org/title/%D0%A0%D0%B0%D1%81%D0%BA%D0%BB%D0%B0%D0%B4%D0%BA%D0%B0_%D0%BA%D0%BE%D0%BD%D1%81%D0%BE%D0%BB%D0%B8 "Раскладка консоли") [US](https://en.wikipedia.org/wiki/File:KB_United_States-NoAltGr.svg "w:File:KB United States-NoAltGr.svg"). Посмотреть список доступных раскладок можно с помощью команды:
`localectl list-keymaps
Чтобы выбрать раскладку, передайте её название команде [loadkeys(1)](https://man.archlinux.org/man/loadkeys.1). Например, чтобы выбрать [русскую](https://en.wikipedia.org/wiki/File:KB_Russian.svg "wikipedia:File:KB Russian.svg") раскладку, выполните команду:
`loadkeys ru
Используйте `Ctrl+Shift` для переключения между английской и русской раскладками.
Для корректного отображения кириллицы нужно выбрать подходящий консольный шрифт. [Консольные шрифты](https://wiki.archlinux.org/title/Linux_console_\(%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9\)#Шрифты "Linux console (Русский)") расположены в каталоге `/usr/share/kbd/consolefonts/` и могут быть выбраны аналогичным способом с помощью команды [setfont(8)](https://man.archlinux.org/man/setfont.8) без указания полного пути и расширения.
Например, для загрузки шрифта стандартного размера с русскими буквами выполните:
`setfont cyr-sun16
Для [экрана HiDPI](https://wiki.archlinux.org/title/HiDPI_\(%D0%A0%D1%83%D1%81%D1%81%D0%BA%D0%B8%D0%B9\)#Консоль_Linux_\(tty\) "HiDPI (Русский)") можно выбрать один из самых больших доступных шрифтов с русскими буквами:
`setfont ter-c32b
#### 1.6. Проверка режима загрузки

Проверьте, в каком режиме загружена система:

`cat /sys/firmware/efi/fw_platform_size`

Если вывод `64` — UEFI. Если файл отсутствует — BIOS (Legacy).

#### 1.7. Подключение к интернету

Проверьте подключение:

`ping archlinux.org`

Для подключения к Wi-Fi используйте `iwctl`:

`iwctl`

Посмотрите список устройств:

`device list`

Найдите доступные сети:

```
station wlan0 scan
station wlan0 get-networks
```

Подключитесь к сети:

`station wlan0 connect "Название сети"`

Выйдите из оболочки:

`exit`

#### 1.8. Обновление системных часов

```
timedatectl set-ntp true
timedatectl status
```

#### 1.9. Разметка диска

Посмотрите список дисков:

`lsblk`

Запустите утилиту разметки:

`cfdisk /dev/sda`

Для UEFI рекомендуется GPT со следующими разделами:

|Раздел|Размер|Тип|
|---|---|---|
|EFI|1 ГиБ|EFI System|
|Root (`/`)|Остальное место|Linux filesystem|

При необходимости создайте отдельный раздел `/home` или Swap.

Сохраните изменения и выйдите из `cfdisk`.

#### 1.10. Форматирование разделов

Предположим:

- `/dev/sda1` — EFI;
    
- `/dev/sda2` — Root.
    

Отформатируйте EFI-раздел:

`mkfs.fat -F 32 /dev/sda1`

Отформатируйте корневой раздел:

`mkfs.ext4 /dev/sda2`

**Внимание:** форматирование удаляет данные на выбранных разделах.

#### 1.11. Монтирование разделов

```
mount /dev/sda2 /mnt
mount --mkdir /dev/sda1 /mnt/boot
```

Проверьте результат:

`lsblk`

#### 1.12. Выбор зеркал

Откройте список зеркал:

`nano /etc/pacman.d/mirrorlist`

При необходимости переместите ближайшие к вам зеркала в начало списка.

#### 1.13. Установка основных пакетов

`pacstrap -K /mnt base linux linux-firmware base-devel networkmanager sudo nano vim`

Для Intel:

`pacstrap -K /mnt intel-ucode`

Для AMD:

`pacstrap -K /mnt amd-ucode`

#### 1.14. Создание fstab

`genfstab -U /mnt >> /mnt/etc/fstab`

Проверьте файл:

`cat /mnt/etc/fstab`

#### 1.15. Переход в установленную систему

`arch-chroot /mnt`

### 2. Настройка системы

#### 2.1. Часовой пояс

Чтобы посмотреть список регионов введите
`ls /usr/share/zoneinfo/{ваша часть света}

После чего настройте часовой пояс, например Москва:
```
ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
hwclock --systohc
```

#### 2.2. Локализация

Откройте файл:

`nano /etc/locale.gen`

Раскомментируйте:

```
en_US.UTF-8 UTF-8
ru_RU.UTF-8 UTF-8
```

Сгенерируйте локали:

`locale-gen`

и создайте конфиг: `nano /etc/locale.conf`

Добавьте:
`LANG=ru_RU.UTF-8`
#### 2.3. Имя компьютера

Создайте файл:

`nano /etc/hostname`

Укажите имя компьютера, например `arch`

Откройте `/etc/hosts`:

`nano /etc/hosts`

Добавьте:

```
127.0.0.1 localhost
::1 localhost
127.0.1.1 arch.localdomain arch
```
(если вы указывали другое имя компьютера замените arch на то которое указали в `/etc/hostname`)
#### 2.4. Пароль root
Введите `passwd` и дважды введите новый пароль для root
#### 2.5. Создание пользователя

```
useradd -m -G wheel -s /bin/bash имя_пользователя
passwd имя_пользователя
```
и дважды введите новый пароль

Откройте sudoers:

`EDITOR=nano visudo`

Раскомментируйте строку:

`%wheel ALL=(ALL:ALL) ALL`

#### 2.6. Настройка сети

Включите NetworkManager:

`systemctl enable NetworkManager`

Дополнительно можно установить апплет:

`pacman -S network-manager-applet`

#### 2.7. Установка загрузчика

**Вариант 1. systemd-boot (UEFI)**

`bootctl install`

Откройте конфигурацию:

`nano /boot/loader/loader.conf`

Добавьте:

```
default arch.conf
timeout 3
console-mode max
editor no
```

Узнайте UUID корневого раздела:

`blkid`

Создайте загрузочную запись:

`nano /boot/loader/entries/arch.conf`

Для Intel:

```
title Arch Linux
linux /vmlinuz-linux
initrd /intel-ucode.img
initrd /initramfs-linux.img
options root=UUID=ВАШ_UUID rw
```

Для AMD замените `intel-ucode.img` на `amd-ucode.img`.

Если микрокод не установлен, удалите соответствующую строку `initrd`.

Замените `ВАШ_UUID` на UUID корневого раздела.

**Вариант 2. GRUB (UEFI)**

```
pacman -S grub efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg
```

**Вариант 3. GRUB (BIOS)**

```
pacman -S grub
grub-install --target=i386-pc /dev/sda
grub-mkconfig -o /boot/grub/grub.cfg
```

Вместо `/dev/sda` укажите свой накопитель.

#### 2.8. Завершение установки

Выйдите из chroot:

`exit`

Размонтируйте разделы:

`umount -R /mnt`

Перезагрузите компьютер:

`reboot`

Извлеките установочный носитель.

### 3. Установка BSPWM

#### 3.1. Установка Xorg

`sudo pacman -S xorg-server xorg-xinit xorg-xrandr xorg-xsetroot`

Драйверы видеокарты:

NVIDIA:

`sudo pacman -S nvidia nvidia-utils`

AMD:

`sudo pacman -S mesa xf86-video-amdgpu`

Intel:

`sudo pacman -S mesa`

#### 3.2. Установка BSPWM и компонентов

`sudo pacman -S bspwm sxhkd`

Дополнительные программы:

`sudo pacman -S polybar rofi picom feh alacritty dunst`

Шрифты:

`sudo pacman -S ttf-dejavu noto-fonts noto-fonts-emoji`

#### 3.3. Создание конфигурационных файлов

Создайте каталоги:

```
mkdir -p ~/.config/bspwm
mkdir -p ~/.config/sxhkd
```

Скопируйте примеры конфигураций:

```
cp /usr/share/doc/bspwm/examples/bspwmrc ~/.config/bspwm/
cp /usr/share/doc/bspwm/examples/sxhkdrc ~/.config/sxhkd/
```

Добавьте права на выполнение:

`chmod +x ~/.config/bspwm/bspwmrc`

#### 3.4. Настройка запуска BSPWM

Создайте файл `~/.xinitrc`:

`nano ~/.xinitrc`

Добавьте:

`exec bspwm`

Откройте конфигурацию BSPWM:

`nano ~/.config/bspwm/bspwmrc`

Добавьте запуск компонентов:

```
#!/bin/sh
sxhkd &
picom &
dunst &
polybar example &
feh --bg-scale ~/Pictures/wallpaper.jpg &
```

Убедитесь, что файл исполняемый:

`chmod +x ~/.config/bspwm/bspwmrc`

#### 3.5. Первый запуск

Запустите графическое окружение:

`startx`

### 4. Дополнительная настройка

Скопируйте конфиги из папки dotfiles в этом репозитории в `~/.config/`:

```
~/.config/
├── bspwm/
│   └── bspwmrc
├── sxhkd/
│   └── sxhkdrc
├── polybar/
│   └── config.ini
├── rofi/
│   └── config.rasi
└── picom/
    └── picom.conf
```

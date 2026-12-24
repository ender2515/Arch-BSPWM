# Установка второго Arch Linux рядом с уже установленным

В данном руководстве рассмотрена установка второго чистого Arch Linux на один NVMe SSD, на котором уже установлен первый Arch Linux.

За основу взят [оригинальный гайд Arch-BSPWM](https://github.com/ender2515/Arch-BSPWM/blob/main/documents/arch-installing-ru.md).

## Основные отличия

- Уменьшение существующего раздела `/dev/nvme0n1p3`.
- Создание отдельного раздела для второго Arch Linux.
- Использование существующего EFI-раздела без форматирования.
- Установка отдельного загрузчика GRUB.
- Базовая настройка второй системы.

> [!WARNING]
> Перед началом установки обязательно сделайте резервную копию важных данных.

---

# Часть 1. Подготовка диска

## 1. Загрузка с Live USB

Подготовьте загрузочную флешку с Arch Linux и загрузитесь с неё через Boot Menu.

После загрузки в Arch ISO проверьте разметку диска:

```bash
lsblk -o NAME,SIZE,FSTYPE,FSAVAIL,FSUSE%,MOUNTPOINTS
```

Дополнительно:

```bash
fdisk -l /dev/nvme0n1
```

Предполагаемая схема:

| Раздел | Назначение |
|---|---|
| `/dev/nvme0n1p1` | EFI-раздел |
| `/dev/nvme0n1p3` | Первый Arch Linux |
| Свободное место | Второй Arch Linux |

**Важно:** обязательно проверьте реальные номера разделов.

## 2. Уменьшение раздела `/dev/nvme0n1p3`

Для освобождения места воспользуемся GParted.

Скачать GParted Live можно здесь:

https://gparted.org/livecd.php

1. Скачайте GParted Live.
2. Запишите образ на флешку.
3. Загрузитесь с неё.
4. Запустите GParted.
5. Выберите накопитель `/dev/nvme0n1`.
6. Найдите `/dev/nvme0n1p3`.

Убедитесь, что выбран правильный раздел и он не смонтирован.

### Изменение размера

1. Нажмите правой кнопкой мыши на `/dev/nvme0n1p3`.
2. Выберите `Resize/Move`.
3. Уменьшите раздел, освободив необходимое пространство.

Например, можно выделить под второй Arch 60–100 ГБ.

4. Убедитесь, что свободное пространство находится после `p3`.
5. Нажмите `Resize/Move`.
6. Нажмите `Apply All Operations`.
7. Дождитесь окончания операции.

> [!IMPORTANT]
> Инструкция рассчитана на обычный раздел с поддерживаемой файловой системой, например ext4. Для LUKS, LVM, RAID и других сложных конфигураций необходим отдельный порядок действий.

После завершения перезагрузитесь с установочной флешки Arch Linux.

## 3. Проверка свободного пространства

Выполните:

```bash
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS
```

Проверьте таблицу разделов:

```bash
fdisk -l /dev/nvme0n1
```

Убедитесь, что появилось неразмеченное пространство.

---

# Часть 2. Установка второго Arch Linux

## 1. Подключение к интернету

Для Wi-Fi:

```bash
iwctl
```

Внутри оболочки:

```bash
device list
station wlan0 scan
station wlan0 get-networks
station wlan0 connect "Имя_WiFi"
exit
```

Проверяем соединение:

```bash
ping -c 3 archlinux.org
```

Синхронизируем время:

```bash
timedatectl set-ntp true
```

## 2. Создание раздела

Запускаем разметчик:

```bash
cfdisk /dev/nvme0n1
```

Выберите GPT.

Найдите свободное пространство, появившееся после уменьшения `p3`.

Создайте новый раздел:

- Размер: всё доступное свободное пространство или выбранная часть.
- Тип: `Linux filesystem`.

Предположим, новый раздел получил номер `p4`.

Сохраните изменения через `Write`, подтвердите командой `yes` и выйдите через `Quit`.

> [!CAUTION]
> Не удаляйте и не форматируйте существующие разделы.
>
> - `/dev/nvme0n1p1` — не трогаем.
> - `/dev/nvme0n1p3` — не трогаем.
> - Новый раздел предназначен для второй системы.

Проверьте результат:

```bash
lsblk -f
```

## 3. Форматирование нового раздела

Форматируем только новый раздел:

```bash
mkfs.ext4 /dev/nvme0n1p4
```

**EFI-раздел повторно форматировать не нужно!**

## 4. Монтирование разделов

Монтируем новый корневой раздел:

```bash
mount /dev/nvme0n1p4 /mnt
```

Монтируем существующий EFI-раздел:

```bash
mount --mkdir /dev/nvme0n1p1 /mnt/boot
```

Проверяем:

```bash
lsblk -f
```

В `/mnt` должен находиться новый корневой раздел, а в `/mnt/boot` — существующий EFI-раздел.

> [!NOTE]
> Если первый Arch использует точку монтирования EFI `/efi`, можно использовать `/mnt/efi` и соответственно изменить команды установки GRUB.

## 5. Установка базовой системы

Для AMD:

```bash
pacstrap -K /mnt base linux linux-headers linux-firmware amd-ucode base-devel nano git networkmanager grub efibootmgr
```

Для Intel замени `amd-ucode` на `intel-ucode`.

Генерируем таблицу монтирования:

```bash
genfstab -U /mnt >> /mnt/etc/fstab
```

Проверяем:

```bash
cat /mnt/etc/fstab
```

В ней должны присутствовать UUID нового корневого раздела и существующего EFI-раздела.

Входим в установленную систему:

```bash
arch-chroot /mnt
```

---

# Часть 3. Базовая настройка системы

## 1. Часовой пояс

```bash
ln -sf /usr/share/zoneinfo/Europe/Moscow /etc/localtime
hwclock --systohc
```

При необходимости замени часовой пояс на свой.

## 2. Локализация

Открываем:

```bash
nano /etc/locale.gen
```

Раскомментируем:

```text
en_US.UTF-8 UTF-8
ru_RU.UTF-8 UTF-8
```

Генерируем локали:

```bash
locale-gen
```

Создаём конфигурацию:

```bash
echo "LANG=en_US.UTF-8" > /etc/locale.conf
```

## 3. Имя компьютера

Задаём второму Arch отдельное имя:

```bash
echo "archlinux-2" > /etc/hostname
```

## 4. Пароль root и создание пользователя

Устанавливаем пароль администратора:

```bash
passwd
```

Создаём пользователя:

```bash
useradd -m -G wheel -s /bin/bash user2
passwd user2
```

Устанавливаем sudo:

```bash
pacman -S sudo
```

Открываем конфигурацию:

```bash
EDITOR=nano visudo
```

Раскомментируем строку:

```text
%wheel ALL=(ALL:ALL) ALL
```

## 5. Настройка сети

Включаем NetworkManager:

```bash
systemctl enable NetworkManager
```

---

# Часть 4. Настройка загрузчика GRUB

## 1. Установка отдельного загрузчика

Устанавливаем второй экземпляр GRUB:

```bash
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB-ARCH2
```

Файлы нового загрузчика будут находиться отдельно от файлов первого GRUB.

Пример структуры EFI:

```text
EFI/
├── GRUB/
├── GRUB-ARCH2/
└── ...
```

## 2. Генерация конфигурации

Создаём конфигурацию второго GRUB:

```bash
grub-mkconfig -o /boot/grub/grub.cfg
```

Проверяем записи UEFI:

```bash
efibootmgr -v
```

> [!IMPORTANT]
> Наличие двух загрузчиков не означает, что меню одного GRUB автоматически будет содержать обе системы. На первом этапе можно выбирать нужный Arch через Boot Menu BIOS/UEFI.

Не устанавливайте второй GRUB с `--bootloader-id=GRUB`, если первый загрузчик уже использует такое имя.

## 3. Завершение установки

Выходим из chroot:

```bash
exit
```

Размонтируем разделы:

```bash
umount -R /mnt
```

Перезагружаемся:

```bash
reboot
```

Извлеките установочную флешку.

Через Boot Menu выберите `GRUB-ARCH2` и загрузитесь во второй Arch Linux.

---

# Часть 5. Проверка двух систем

После завершения установки рекомендуется проверить:

1. Первый Arch Linux загружается через старый GRUB.
2. Второй Arch Linux загружается через `GRUB-ARCH2`.
3. Файловая система первого Arch осталась нетронутой.
4. Вторая система использует собственный корневой раздел.
5. Обе системы используют общий EFI-раздел.
6. Во второй системе работает NetworkManager.
7. Пользователь имеет права sudo.

## Итоговая схема разделов

| Раздел | Назначение |
|---|---|
| `/dev/nvme0n1p1` | Общий EFI-раздел |
| `/dev/nvme0n1p2` | Другой существующий раздел |
| `/dev/nvme0n1p3` | Первый Arch Linux (уменьшенный) |
| `/dev/nvme0n1p4` | Второй Arch Linux |

Номера разделов приведены для примера.

**Результат:** на одном NVMe SSD находятся две независимые установки чистого Arch Linux. У каждой своя корневая файловая система, свои пакеты и пользовательские настройки. EFI-раздел общий, а загрузчики GRUB установлены отдельно.

---

# Полезные материалы

- [Исходный гайд Arch-BSPWM](https://github.com/ender2515/Arch-BSPWM/blob/main/documents/arch-installing-ru.md).
- [ArchWiki — Installation Guide](https://wiki.archlinux.org/title/Installation_guide).
- [ArchWiki — Parted](https://wiki.archlinux.org/title/Parted).
- [ArchWiki — EFI System Partition](https://wiki.archlinux.org/title/EFI_system_partition).
- [GParted Live](https://gparted.org/livecd.php).

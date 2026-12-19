#!/usr/bin/env bash

theme="$HOME/.config/rofi/catppuccin.rasi"

# Получаем текущий активный профиль
current=$(asusctl profile get | awk '{print $NF}')

# Пункты меню с иконками (требуется Nerd Font, который уже есть в сборке ZProger)
quiet="Quiet (Тихий)"
balanced="Balanced (Сбалансированный)"
performance="Performance (Турбо)"

# Формируем список
options="$quiet\n$balanced\n$performance"

# Запускаем rofi (используем стандартный стиль или тему из сборки)
chosen="$(echo -e "$options" | rofi -dmenu -i -p "Профиль [$current]" -theme-str 'window {width: 350px;} listview {lines: 3;}')"

# Обрабатываем выбор
case $chosen in
    "$quiet")
        asusctl profile set Quiet
        notify-send -u low "ASUS Profile" "Включен режим: Quiet (Тихий)"
        ;;
    "$balanced")
        asusctl profile set Balanced
        notify-send -u normal "ASUS Profile" "Включен режим: Balanced"
        ;;
    "$performance")
        asusctl profile set Performance
        notify-send -u critical "ASUS Profile" "Включен режим: Performance (Турбо)"
        ;;
esac

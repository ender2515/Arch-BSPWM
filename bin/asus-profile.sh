#!/usr/bin/env bash
# This is a utility for changing the operating profile of ASUS laptops.
theme="$HOME/.config/rofi/catppuccin.rasi"

current=$(asusctl profile get | awk '{print $NF}')

quiet="Quiet"
balanced="Balanced"
performance="Performance"

options="$quiet\n$balanced\n$performance"

chosen="$(echo -e "$options" | rofi -dmenu -i -p "Профиль [$current]" -theme-str 'window {width: 350px;} listview {lines: 3;}')"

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

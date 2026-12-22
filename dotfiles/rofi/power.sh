#!/usr/bin/env bash

# Print the 5 menu items with standard desktop theme icons
if [ -z "$1" ]; then
    echo -en "Lock\n"
    echo -en "Logout\n"
    echo -en "Suspend\n"
    echo -en "Hibernate\n"
    echo -en "Poweroff\n"
    exit 0
fi

# Execute the matching command in the background so Rofi exits cleanly
case "$1" in
    "Lock")
        loginctl lock-session >/dev/null 2>&1 & ;;
    "Logout")
        loginctl terminate-user "$USER" >/dev/null 2>&1 & ;;
    "Suspend")
        systemctl suspend >/dev/null 2>&1 & ;;
    "Hibernate")
        systemctl hibernate >/dev/null 2>&1 & ;;
    "Poweroff")
        systemctl poweroff >/dev/null 2>&1 & ;;
esac

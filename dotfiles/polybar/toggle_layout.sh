#!/usr/bin/env bash

if setxkbmap -query | grep -q "layout:\s*us"; then
    setxkbmap ru,us
else
    setxkbmap us,ru
fi

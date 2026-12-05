#!/usr/bin/env zsh

if command_exists systemctl; then
  alias reboot="systemctl reboot"
  alias restart="reboot"
  alias poweroff="systemctl poweroff"
  alias shutdown="poweroff"
fi

if command_exists flatpak && flatpak list | grep -q wezterm; then
  alias wezterm="flatpak run org.wezfurlong.wezterm"
fi

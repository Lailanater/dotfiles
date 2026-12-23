#!/usr/bin/env zsh

if command_exists systemctl; then
  alias reboot="systemctl reboot"
  alias restart="reboot"
  alias poweroff="systemctl poweroff"
  alias shutdown="poweroff"
fi

alias sudo="sudo "
alias ls="eza --long"
alias ff="fastfetch"
alias vim="neovim"
alias lg="lazygit"
alias pn="pnpm"
alias compose="docker compose"
alias pf="pitchfork"

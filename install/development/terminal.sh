#!/bin/bash

# dev and some tuis
sudo pacman -S --noconfirm --needed \
  rust clang llvm bash-completion \
  imagemagick lazydocker \
  nethogs dust udisks2 usb_modeswitch exiftool \
  tree reflector jq btop wl-clipboard fzf fd eza fastfetch \
  ripgrep impala inetutils unzip less btop

# Pixi (uv but better)
if ! command -v pixi &>/dev/null; then
  export PIXI_NO_PATH_UPDATE=1
  sudo pacman -S --noconfirm --needed pixi
fi

#!/bin/bash

# Copy over Autarky configs
cp -R ~/.local/share/autarky/config/* ~/.config/

# bash tmux configs
cp ~/.local/share/autarky/default/bashrc ~/.bashrc
cp ~/.local/share/autarky/default/bash_profile ~/.bash_profile
cp ~/.local/share/autarky/default/inputrc ~/.inputrc
cp ~/.local/share/autarky/default/tmux.conf ~/.tmux.conf
cp ~/.local/share/autarky/default/xcompose ~/.config/XCompose

# enable config drift checker
git -C "$HOME/.local/share/autarky" config core.hooksPath "$HOME/.local/share/autarky/.githooks"

# Ensure application directory exists for update-desktop-database
mkdir -p ~/.local/share/applications

# Setup GPG configuration with multiple keyservers for better reliability
sudo mkdir -p /etc/gnupg
sudo cp ~/.local/share/autarky/default/gpg/dirmngr.conf /etc/gnupg/
sudo chmod 644 /etc/gnupg/dirmngr.conf
sudo gpgconf --kill dirmngr || true
sudo gpgconf --launch dirmngr || true

# Set common git options
git config --global pull.rebase true
git config --global init.defaultBranch master
# remember access tokens on local device
git config --global credential.helper store


# Set identification from install inputs
if [[ -n "${AUTARKY_USER_NAME//[[:space:]]/}" ]]; then
  git config --global user.name "$AUTARKY_USER_NAME"
fi

if [[ -n "${AUTARKY_USER_EMAIL//[[:space:]]/}" ]]; then
  git config --global user.email "$AUTARKY_USER_EMAIL"
fi

# diable laptop lid sleeping for laptops
sudo mkdir -p /etc/systemd/logind.conf.d
sudo bash -c 'cat > /etc/systemd/logind.conf.d/lid.conf <<EOF
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
EOF'

# set mode for apple keyboards (you never know...)
if [[ ! -f /etc/modprobe.d/hid_apple.conf ]]; then
  echo "options hid_apple fnmode=2" | sudo tee /etc/modprobe.d/hid_apple.conf
fi


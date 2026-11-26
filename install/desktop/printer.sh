#!/bin/bash

sudo pacman -S --noconfirm --needed cups cups-pdf cups-filters system-config-printer hplip
sudo systemctl enable --now cups.service

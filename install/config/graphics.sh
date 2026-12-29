#!/usr/bin/env bash
sudo -v

if ! lspci | grep -qi nvidia; then

    sudo pacman -S --needed --noconfirm \
        mesa \
        vulkan-icd-loader \
        lib32-mesa \
        lib32-vulkan-icd-loader

    if lspci | grep -qi 'VGA.*Intel\|Display.*Intel\|3D.*Intel'; then
        sudo pacman -S --needed --noconfirm \
            vulkan-intel \
            lib32-vulkan-intel
    fi

    if lspci | grep -qi 'VGA.*AMD\|Display.*AMD\|3D.*AMD'; then
        sudo pacman -S --needed --noconfirm \
            vulkan-radeon \
            lib32-vulkan-radeon
    fi

    sudo mkinitcpio -P
    exit 0
fi

KERNEL_HEADERS=()

while IFS= read -r kernel; do
    case "$kernel" in
        linux)          KERNEL_HEADERS+=(linux-headers) ;;
        linux-lts)      KERNEL_HEADERS+=(linux-lts-headers) ;;
        linux-zen)      KERNEL_HEADERS+=(linux-zen-headers) ;;
        linux-hardened) KERNEL_HEADERS+=(linux-hardened-headers) ;;
    esac
done < <(pacman -Qq | grep -Ex 'linux|linux-lts|linux-zen|linux-hardened' || true)

if [[ ${#KERNEL_HEADERS[@]} -eq 0 ]]; then
    echo "No supported installed kernel found. Install matching kernel headers."
    exit 1
fi

sudo pacman -S --needed --noconfirm \
    "${KERNEL_HEADERS[@]}" \
    nvidia-open-dkms \
    nvidia-utils \
    egl-wayland

sudo install -d /etc/modprobe.d
sudo tee /etc/modprobe.d/nvidia.conf >/dev/null <<'EOF'
options nvidia_drm modeset=1
EOF

sudo cp -a /etc/mkinitcpio.conf \
    "/etc/mkinitcpio.conf.nvidia.bak.$(date +%Y%m%d%H%M%S)"

sudo python3 - <<'PY'
from pathlib import Path
import re
import sys

path = Path("/etc/mkinitcpio.conf")
content = path.read_text()

match = re.search(r"(?m)^MODULES=\(([^)]*)\)", content)

if not match:
    sys.exit("Could not find MODULES=(...) in mkinitcpio.conf")

modules = match.group(1).split()

required = [
    "nvidia",
    "nvidia_modeset",
    "nvidia_uvm",
    "nvidia_drm",
]

for module in reversed(required):
    if module not in modules:
        modules.insert(0, module)

replacement = "MODULES=(" + " ".join(modules) + ")"

path.write_text(
    content[:match.start()] + replacement + content[match.end():]
)
PY

# roll everything into a ball
sudo mkinitcpio -P

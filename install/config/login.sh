#!/usr/bin/env bash
sudo -v

# --------------------------------------------------
# Packages
# --------------------------------------------------

sudo pacman -S --noconfirm --needed \
    plymouth ly cryptsetup mkinitcpio

# --------------------------------------------------
# LUKS detection
# --------------------------------------------------

LUKS_UUID=""

if sudo cryptsetup status root &>/dev/null; then
    LUKS_DEVICE=$(
        sudo cryptsetup status root |
        awk '/^[[:space:]]*device:/ {print $2; exit}'
    )

    if [[ -b "$LUKS_DEVICE" ]]; then
        LUKS_UUID=$(sudo cryptsetup luksUUID "$LUKS_DEVICE")
    fi
fi

if [[ -n "$LUKS_UUID" ]]; then
    USB_DEVICE=$(sudo blkid -L CLAVIS)

    [[ -b "$USB_DEVICE" ]] || {
        echo "LUKS detected, but USB partition CLAVIS was not found."
        exit 1
    }
fi

# --------------------------------------------------
# mkinitcpio
# --------------------------------------------------

sudo python3 - <<'PY'
from pathlib import Path
import re
import sys

path = Path("/etc/mkinitcpio.conf")
content = path.read_text()

match = re.search(r"(?m)^HOOKS=\(([^)]*)\)", content)

if not match:
    sys.exit("Could not find HOOKS=(...) in mkinitcpio.conf")

hooks = match.group(1).split()

if "base" not in hooks:
    sys.exit("Expected base hook.")

hooks = [hook for hook in hooks if hook != "plymouth"]
hooks.insert(hooks.index("base") + 1, "plymouth")

replacement = "HOOKS=(" + " ".join(hooks) + ")"

path.write_text(
    content[:match.start()] + replacement + content[match.end():]
)
PY

# --------------------------------------------------
# UKI kernel command line
# --------------------------------------------------

sudo python3 - "$LUKS_UUID" <<'PY'
from pathlib import Path
import sys

uuid = sys.argv[1]
path = Path("/etc/kernel/cmdline")

args = path.read_text().split()

args = [
    arg for arg in args
    if not arg.startswith((
        "rd.luks.name=",
        "rd.luks.uuid=",
        "rd.luks.key=",
        "rd.luks.options="
    ))
]

if uuid:
    args.extend([
        f"rd.luks.name={uuid}=root",
        f"rd.luks.key={uuid}=/usb.key:LABEL=CLAVIS",
        f"rd.luks.options={uuid}=keyfile-timeout=10s",
    ])

for param in ("quiet", "splash"):
    if param not in args:
        args.append(param)

path.write_text(" ".join(args) + "\n")
PY

# --------------------------------------------------
# Plymouth theme
# --------------------------------------------------

THEME_SOURCE="$HOME/.local/share/autarky/default/plymouth"
THEME_DEST="/usr/share/plymouth/themes/autarky"

if [[ ! -d "$THEME_SOURCE" ]]; then
    echo "Autarky Plymouth theme not found: $THEME_SOURCE"
    exit 1
fi

sudo install -d "$THEME_DEST"
sudo cp -a "$THEME_SOURCE"/. "$THEME_DEST"/

sudo plymouth-set-default-theme autarky

# --------------------------------------------------
# Ly
# --------------------------------------------------

LY_CONFIG="$HOME/.local/share/autarky/default/ly.ini"

if [[ ! -f "$LY_CONFIG" ]]; then
    echo "Ly configuration not found: $LY_CONFIG"
    exit 1
fi

sudo install -Dm644 "$LY_CONFIG" /etc/ly/config.ini

sudo systemctl disable getty@tty1.service
sudo systemctl enable ly@tty1.service

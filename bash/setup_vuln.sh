#!/bin/bash
set -e

USER="ctf"
SUDO_FILE="/etc/sudoers.d/ctf-find"

echo "[+] Creating user..."
id "$USER" &>/dev/null || useradd -m -s /bin/bash "$USER"
echo "$USER:ctfpassword" | chpasswd

echo "[+] Configuring sudo rule..."
echo "$USER ALL=(root) NOPASSWD: /usr/bin/find" > "$SUDO_FILE"
chmod 440 "$SUDO_FILE"

echo "[+] Verifying sudoers syntax..."
visudo -cf "$SUDO_FILE"

echo "[+] Setup complete."
#!/bin/bash
set -e

CTF_USER="ctf"
SUDO_FILE="/etc/sudoers.d/ctf-find"

echo "[+] Creating user..."
id "$CTF_USER" &>/dev/null || useradd -m -s /bin/bash "$CTF_USER"
echo "ctf:CtfP@ssw0rd123!" | chpasswd

echo "[+] Configuring sudo rule..."
echo "$CTF_USER ALL=(root) NOPASSWD: /usr/bin/find" > "$SUDO_FILE"
chmod 440 "$SUDO_FILE"

echo "[+] Verifying sudoers syntax..."
visudo -cf "$SUDO_FILE"

echo "[+] Setup complete."
echo "[+] Effective sudo rules for $CTF_USER:"
 sudo -l -U "$CTF_USER"
 
 echo "[+] Vulnerability validated successfully"

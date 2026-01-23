#!/bin/bash
set -euo pipefail

CTF_USER="ctf"
SUDO_FILE="/etc/sudoers.d/ctf-find"

echo "[+] Removing vulnerable sudo rule..."

if [[ -f "$SUDO_FILE" ]]; then
  rm -f "$SUDO_FILE"
  echo "[+] Sudoers file removed: $SUDO_FILE"
else
  echo "[!] Sudoers file not found, nothing to remove"
fi

echo "[+] Verifying sudoers configuration..."
visudo -c

echo "[+] Checking effective sudo rules for $CTF_USER..."
if id "$CTF_USER" &>/dev/null; then
  sudo -l -U "$CTF_USER" || echo "[!] No sudo rules found for $CTF_USER (expected)"
else
  echo "[!] User $CTF_USER does not exist"
fi

echo "[+] Deleting user $CTF_USER (if exists)..."
if id "$CTF_USER" &>/dev/null; then
  # Kill any running processes owned by the user
  pkill -u "$CTF_USER" || true

  # Delete user and home directory
  userdel -r "$CTF_USER"
  echo "[+] User $CTF_USER deleted successfully"
else
  echo "[!] User $CTF_USER does not exist, nothing to delete"
fi

echo "[+] Exploit cleanup completed successfully"
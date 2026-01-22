#!/bin/bash
set -e

sudo -l -U ctf | grep -q "/usr/bin/find" || {
  echo "[-] Sudo rule missing"
  exit 1
}

sudo -u ctf sudo /usr/bin/find / -maxdepth 0 &>/dev/null || {
  echo "[-] find not executable via sudo"
  exit 2
}

echo "[+] Vulnerability validated"
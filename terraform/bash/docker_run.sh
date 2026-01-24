#!/bin/bash
set -e

echo "[+] Installing Docker..."
sudo apt-get update -y
sudo apt-get install -y docker.io docker-compose

echo "[+] Ensuring Docker is running..."
sudo systemctl enable docker
sudo systemctl start docker

echo "[+] Creating uploads directory..."
sudo mkdir -p /opt/ctfd_data
sudo chown -R 1000:1000 /opt/ctfd_data

echo "[+] Running CTFd Docker container..."
sudo docker run -d \
  --name ctfd \
  --restart always \
  -p 8000:8000 \
  -v /opt/ctfd_data:/opt/CTFd/CTFd/uploads \
  --user root \
  ctfd/ctfd:latest

echo "[+] CTFd deployment complete. You can deploy plugins later via Jenkins."
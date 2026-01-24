#!/bin/bash
set -e

# Make sure uploads folder exists
sudo mkdir -p /opt/ctfd_data

# Run CTFd container
docker run -d \
  --name ctfd \
  --restart always \
  -p 8000:8000 \
  -v /opt/ctfd_data:/opt/CTFd/CTFd/uploads \
  --user root \
  ctfd/ctfd:latest
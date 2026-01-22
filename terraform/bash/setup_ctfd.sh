#!/bin/bash
apt-get update
apt-get install -y docker.io docker-compose git
systemctl enable docker
systemctl start docker

# Create data directory
mkdir -p /opt/ctfd_data

# Docker Compose for CTFd
cat <<EOF >/opt/docker-compose.yml
version: "3"
services:
  ctfd:
    image: ctfd/ctfd:latest
    container_name: ctfd
    ports:
      - "8000:8000"
    volumes:
      - /opt/ctfd_data:/opt/CTFd/CTFd/uploads
    restart: always
EOF

docker-compose -f /opt/docker-compose.yml up -d
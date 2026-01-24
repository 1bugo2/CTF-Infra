#!/bin/bash
set -e
# Stop & remove existing container if exists
if docker ps -a --format '{{.Names}}' | grep -q '^ctfd$'; then
    sudo docker rm -f ctfd
fi

sudo docker run -d \
  --name ctfd \
  --restart always \
  -p 8000:8000 \
  -v /opt/ctfd_data:/opt/CTFd/CTFd/uploads \
  -v /opt/ctf-infrastructure/ctfd/reachability_validator:/opt/CTFd/CTFd/plugins/reachability_validator \
  --user root \
  ctfd/ctfd:latest
  
sudo docker restart ctfd
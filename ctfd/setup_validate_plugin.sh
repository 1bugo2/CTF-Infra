#!/bin/bash
set -e

sudo docker run -d \
  --name ctfd \
  --restart always \
  -p 8000:8000 \
  -v /opt/ctfd_data:/opt/CTFd/CTFd/uploads \
  -v /opt/ctf-infrastructure/ctfd/reachability_validator:/opt/CTFd/CTFd/plugins/reachability_validator \
  --user root \
  ctfd/ctfd:latest
  
sudo docker restart ctfd
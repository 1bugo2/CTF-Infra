#!/bin/bash
set -e

# Optional: allow override later (Jenkins / Terraform)
TARGET_IP="${TARGET_IP:-54.92.167.209}"

docker run -d \
  --name ctfd \
  --restart always \
  -p 8000:8000 \
  -v /opt/ctfd_data:/opt/CTFd/CTFd/uploads \
  -v /opt/ctf-infrastructure/ctfd/reachability_validator:/opt/CTFd/CTFd/plugins/reachability_validator \
  -e TARGET_IP="${TARGET_IP}" \
  --user root \
  ctfd/ctfd:latest
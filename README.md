# CTF Infrastructure



# Overview
This project implements an end-to-end Capture The Flag environment showcasing a real-world sudo privilege escalation vulnerability on Ubuntu using command find.

The solution integrates:

A vulnerable Ubuntu machine configured via Terraform with Bash

AWS infrastructure provisioned using Terraform

A reproducible AMI artifact for redeployment

A demonstration of redeployment

A custom CTFd plugin for infrastructure reachability validation

A Jenkins pipeline that automates provisioning and artifact generation

This design ensures the environment is fully reproducible, CI/CD-friendly, and verifiable.

# Prerequisites
AWS account with IAM access key & secret

A clean slate machine for Jenkins server

GitLab repository access for Jenkins SCM

A clean slate Ubuntu machine for CTFd

# Vulnerable Ubuntu Setup

This task configures an Ubuntu 22.04 system into an intentionally vulnerable CTF target by introducing a controlled sudo misconfiguration using the find binary.

The goal is to demonstrate a sudo-based privilege escalation scenario that can be reproduced reliably for training and CTF purposes.

## Files

**Location:** `bash/`

| File | Purpose |
|------|--------|
| `vuln_setup.sh` | Creates the vulnerable configuration |
| `validate_vuln.sh` | Verifies the misconfiguration exists |
| `cleanup_vuln.sh` | Removes the vulnerable configuration |

---

## Vulnerable Setup Script

**File:** `bash/vuln_setup.sh`

This script performs the following actions:

Creates a user named ctf 

gives them permission to sudo run find passwordless

checks it gave them the correct permissions

## Vulnerable validation Script

**File:** `bash/validate_vuln.sh`

Checks if ctf user have permission in the file /usr/bin/find

Returns error code 1 if sudo role is missing

Returns error code 2 if ctf cannot run the command sudo find

## Vulnerable cleanup Script

**File:** `bash/cleanup_vuln.sh`

Removing ctf user from sudoers find file

killing services running by ctf user

Deleting all ctf user settings and user
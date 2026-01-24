# CTF Infrastructure



# Overview
This project implements an end-to-end Capture The Flag environment showcasing a real-world sudo privilege escalation vulnerability on Ubuntu using command find.

- The solution integrates:
- A vulnerable Ubuntu machine configured via Terraform with Bash
- AWS infrastructure provisioned using Terraform
- A reproducible AMI artifact for redeployment
- A demonstration of redeployment
- A custom CTFd plugin for infrastructure reachability validation
- A Jenkins pipeline that automates provisioning and artifact generation
- This design ensures the environment is fully reproducible, CI/CD-friendly, and verifiable.

---
# Prerequisites
- AWS account with IAM access key & secret
- A clean slate machine for Jenkins server
- GitLab repository access for Jenkins SCM
- A clean slate Ubuntu machine for CTFd

---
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

- Creates a user named ctf 
- Gives them permission to sudo run find passwordless
- Checks it gave them the correct permissions

## Vulnerable validation Script

**File:** `bash/validate_vuln.sh`
This script performs the following actions:

- Checks if ctf user have permission in the file /usr/bin/find
- Returns error code 1 if sudo role is missing
- Returns error code 2 if ctf cannot run the command sudo find

## Vulnerable cleanup Script

**File:** `bash/cleanup_vuln.sh`
This script performs the following actions:

- Removing ctf user from sudoers find file
- killing services running by ctf user
- Deleting all ctf user settings and user


---

## Task 2 – Terraform: AWS Infrastructure

### Overview

This task provisions the AWS infrastructure required to host the vulnerable CTF environment using Terraform.

The infrastructure is intentionally minimal and focused on:

- Networking (VPC, subnet, route table, internet gateway)  
- Security controls (security groups)  
- A vulnerable Ubuntu EC2 instance  
- Automated configuration using user-data  
- Creation of a reusable AMI artifact  
- Re-deployment of a second instance from the AMI(for proof of concept)
- Outputting connection details for integration with CTFd  

The design emphasizes reproducibility, clarity, and CI/CD compatibility.

---

### Prerequisites
to run this terraform manually you the following:
    - AWS key and secret with these roles:
      - AmazonEC2FullAccess
      - AmazonVPCFullAccess
      - IAMFullAccess
  - terraform module (if not installed run following script)
```bash
  #!/bin/bash

# Update package list and install dependencies
sudo apt-get update && sudo apt-get install -y gnupg software-properties-common curl

# Install the HashiCorp GPG key
curl -fsSL https://apt.releases.hashicorp.com | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg

# Add the official HashiCorp repository
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] \
https://apt.releases.hashicorp.com $(lsb_release -cs) main" | \
sudo tee /etc/apt/sources.list.d/hashicorp.list

# Update again and install Terraform
sudo apt-get update && sudo apt-get install -y terraform

# Verify the installation
terraform --version
```



### Infrastructure Components

The Terraform configuration provisions the following resources:

- **VPC**  
  A dedicated VPC to isolate the CTF environment.

- **Subnet (Public)**  
  A public subnet associated with a route table that provides outbound internet access.

- **Internet Gateway**  
  Attached to the VPC to allow the EC2 instances to reach the internet.

- **Route Table**  
  Configured with a default route (`0.0.0.0/0`) pointing to the internet gateway.  
  Associated with the public subnet.

- **Security Group**  
  Allows:
  - SSH (port 22) from anywhere (lab-only)  
  - Optional ICMP from anywhere (lab-only) 

- **EC2 Instance (Base Image Builder)**  
  - Ubuntu 22.04  
  - Bootstrapped via `user_data`  
  - Executes the vulnerable Bash setup script  
  - Used as the source for AMI creation  

- **AMI Artifact**  
  - Captured after the vulnerable configuration completes  
  - Used to ensure future instances are identical and reproducible  

- **EC2 Instance (From AMI)**  
  - Deployed from the custom AMI  
  - Serves as the actual vulnerable CTF target

### User-Data Injection

The initial EC2 instance uses a `user_data` script to:

- Create ctf user
- Create the vulnerability
- Validate the misconfiguration  


### AMI  and redeployment
The Terraform captures the initial EC2 instance after it been missconfigured
then redploy it to show case scalebility

### Terraform Structure

Terraform files are organized under the `terraform/` directory and include:

- **main.tf**  
  defines all infrastracture components and instances

- **outputs.tf**  
  Exposes infrastructure details for Jenkins and CTFd integration.

- **variables.tf**  
  Defines configurable parameters such as region, instance type, and key pair name.

- **modules**  
  folder where all modules are located in

  - **bash**  
  folder that contains the bash scripts (for home lab only the setup_vuln.sh is used)


### Terraform modules
- **ec2_instance**  
  defines how EC2 is created

- **networking**  
  defines how all networking components are created

- **ami**  
  defines how the ami is captured

- **sg**  
  defines how Security group are created


### Outputs

Terraform exports the following outputs:

- **ctf_instance_public_ip**  
  Public IP address of the vulnerable instance.

- **ctf_instance_id**  
  Instance ID of the deployed vulnerable EC2.

- **ctf_instance_from_ami_id**  
  ID of the generated AMI  deplyoed EC2.

- **ctf_instance_from_ami_public_ip**  
  Public IP address of the Instance deployed from the AMI.

- **vpc_id**  
  ID of the VPC deployed.

- **subnet_id**  
  ID subnet deployed.

- **vuln_security_group_id**  
  ID of the SG of the vulnerable machines

These outputs are consumed by the Jenkins pipeline and passed to the CTFd plugin layer.


### Deployment Instructions

To provision the infrastructure manually:

```bash
cd terraform
terraform init
terraform apply 
yes #when prompted to confirm deployment
```
after succesfull deployment, terraform prints
all of our outputs

### Destruction Instructions
```bash
cd terraform
terraform destroy
yes #when prompted to confirm deployment
```
This removes all AWS resources created by this project.

# Task

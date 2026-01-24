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
      - EC2 Key Pair → ec2:CreateKeyPair, ec2:DeleteKeyPair, ec2:DescribeKeyPairs

      - Lookup Ubuntu AMI → ec2:DescribeImages

      - VPC/Subnet/Networking → ec2:CreateVpc, ec2:CreateSubnet, ec2:CreateInternetGateway, ec2:CreateRouteTable, etc.

      - Security Groups → ec2:CreateSecurityGroup, ec2:AuthorizeSecurityGroupIngress, etc.

      - Launch EC2 Instances → ec2:RunInstances, ec2:TerminateInstances, ec2:ModifyInstanceAttribute

      - Create AMIs → ec2:CreateImage, ec2:DeregisterImage, ec2:DescribeImages

      - Volumes & Snapshots → ec2:CreateSnapshot, ec2:DeleteSnapshot, ec2:CreateVolume, ec2:AttachVolume

      - Tagging → ec2:CreateTags, ec2:DeleteTags
      - I used 
  - terraform module (if not installed run following script)
    **guide** https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli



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

- **Vuln Security Group**  
  Allows:
  - SSH (port 22) from anywhere (lab-only)  
  - ICMP from anywhere (lab-only) 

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

- **EC2 Instance CTFd**  
  - Ubunto 22.04 
  - CTFd and docker installed with user_data

- **CTFd Security Group**  
  Allows:
  - SSH (port 22) from anywhere (lab-only)
  - port 8000 from anywhere (lab only) access to the application  
  - ICMP from anywhere (lab-only)


### User-Data Injection

The initial EC2 instance uses a `user_data` script to:

- Create ctf user
- Create the vulnerability
- Validate the misconfiguration  


### AMI  and redeployment
The Terraform captures the initial EC2 instance after it been missconfigured
then redploy it to show case scalebility

### CTFd deployment
The EC2 instance uses user_data to deploy the CTFd with docker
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

- **ctfd_instance_public_ip**  
  ID of the SG of the vulnerable machines

- **ctfd_instance_id**  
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

# Task 3 CTFd Deployment

## Overview
The deployment is handled via a shell script that performs Automated Containerization with command docker run
  the script does:
  - Updates the system and installs the Docker engine.
  - Ensures the Docker daemon is active and enabled on boot.
  - Creates a persistent directory at /opt/ctfd_data to ensure CTF challenges and uploads aren't lost if the container restarts.
  - CTFd instance on Port 8000
## Initial admin setup
2. Initial Admin Setup
Once the deployment is complete, follow these steps to integrate and configure the platform:

  - Access the Interface: Open your browser and navigate to http://<EC2_PUBLIC_IP>:8000.

## Setup Wizard:
  - create you event name and discription
  - choose team or user Mode
  - choose visibility setting and/or team size if applicable
  - enter your admin username, email and password
  - you can set the start adn end time and dates

The Jenkins pipeline is pre-configured to deploy the reachability_validator plugin into /opt/ctf-infrastructure/ctfd/reachability_validator.
and can be accessed in http://<EC2_PUBLIC_IP>:8000/admin/validate

# task 4 Environment reachability plugin

## Overview
This task involves integrating the infrastructure data (AWS IP addresses) into the CTFd application layer via a custom Python plugin.

### The artifact action
To satisfy the requirement of passing Terraform outputs to Python, the plugin uses a File-based Artifact approach.
  - Mechanism: The Jenkins pipeline executes terraform output, captures the JSON, and writes a config.json file directly into the plugin's source directory on the EC2 instance.
  - Docker run script sets the folder for plugin to be **/opt/ctf-infrastructure/ctfd/reachability_validator**
  - the plugin looks for the json file in it own directory
### the Validation action
The core logic of the validation is to check SSH avilability, as the vulnerability can be accessed via ssh it is more acurate then ICMP
 - Target is Port 22 (SSH) on vulnerable instance
 - Uses the Python socket library with a 3-second timeout to prevent the CTFd UI from hanging during the check
 - Logic:
  - Extracts vulnerable_instance_ip from the JSON artifact
  - Attempts a stream connection
  - Returns a JSON response with the success/fail status and the target IP

### API exposure
The plugin registers a custom Blueprint, exposing the functionality via a REST API endpoint.
  - Endpoint: GET /admin/validate
  - Visibility: This allows administrators to trigger a health check via a browser or an automated monitoring tool

# task 5 Jenkins Installation and setup
I chose to install jenkins on a EC2(ubuntu 22.04) for simplicity

## AWS Preparation (Pre-requisites)
Before running Terraform or Jenkins, you must manually prepare the AWS environment:
  - Create Key Pair: Create a .pem key pair (e.g., ctf-key.pem) in the AWS Console. This key is required to create an instance
  - IAM user: to use terraform with same roles:


























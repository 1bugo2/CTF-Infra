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

# Repository / Infrastructure Architecture Overview
## System Architecture Overview

This section shows the high-level architecture of the CTF infrastructure, highlighting how components interact from infrastructure to application.

## System Architecture Overview
This project is end to end deployment of vulnerable machine for a CTF(Capture The Flag).
  - Jenkis pipeline is deploying the CTF and configure it:
    - Using terraform to deploy infrastracture as code
    - validate with scripts the machine for the CTF is vulnerable
    - deploying a plugin on the CTFd instance and pass the outputs of the terraform
    - with paramater all infrastracture is destroy with terraform
### Note on AWS Credentials & IAM

AWS IAM users, roles, and access keys must be created manually.

This is a hard requirement due to AWS security boundaries:
Terraform and Jenkins cannot bootstrap an AWS account without
pre-existing credentials.

This project assumes:
- A valid AWS account already exists
- An IAM user with the required permissions is created
- Access keys are securely stored in Jenkins credentials

All infrastructure *after that point* is fully automated.

### note on SSH key handeling
In production, SSH keys should be generated manually and stored securely. The pipeline-generated key is only for demonstration.
## Quick Start

1. Install Jenkins and Terraform (see Task 5).
2. Add AWS credentials in Jenkins as:
   - aws-access-key
   - aws-secret-key
3. Create a new Jenkins pipeline pointing to this repo. 
4. Click "Build Now".
5. Open http://<CTFd_IP>:8000 and complete admin setup.
6. Validate reachability at /admin/validate.



# Task 1 vulnerable Ubuntu script

This task configures an Ubuntu 22.04 system into an intentionally vulnerable CTF target by introducing a controlled sudo misconfiguration using the find binary.

The goal is to demonstrate a sudo-based privilege escalation scenario that can be reproduced reliably for training and CTF purposes.

## Files

**Location:** `bash/`

| File | Purpose |
|------|--------|
| `vuln_setup.sh` | Creates the vulnerable configuration |
| `validate_vuln.sh` | Verifies the misconfiguration exists |
| `cleanup_vuln.sh` | Removes the vulnerable configuration |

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

### Technical Requirements Fulfillment
  - script creates a non root user
  - he can run find comand without password
  - permission is set on specificly this command and not overpermissive
  - script verifying sudoers syntax and Effective sudo rules for, so we are not exploiting the full vulnerability
  - I created a validate script if the vulnerability was set correctly checking if Sudo rule missing or find not executable via sudo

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

### Prerequisites
to run this terraform manually you need  the following:
  - AWS IAM user with this roles:

    - EC2 Key Pair: ec2:CreateKeyPair, ec2:DeleteKeyPair, ec2:DescribeKeyPairs

    - Lookup Ubuntu AMI: ec2:DescribeImages

    - VPC/Subnet/Networking: ec2:CreateVpc, ec2:CreateSubnet, ec2:CreateInternetGateway, ec2:CreateRouteTable, etc.

    - Security Groups: ec2:CreateSecurityGroup, ec2:AuthorizeSecurityGroupIngress, etc.

    - Launch EC2 Instances: ec2:RunInstances, ec2:TerminateInstances, ec2:ModifyInstanceAttribute

    - Create AMIs: ec2:CreateImage, ec2:DeregisterImage, ec2:DescribeImages

    - Volumes & Snapshots: ec2:CreateSnapshot, ec2:DeleteSnapshot, ec2:CreateVolume, ec2:AttachVolume

    - Tagging: ec2:CreateTags, ec2:DeleteTags
  - I used: AmazonEC2FullAccess, AmazonVPCFullAccess (as it is a personal account)
  - create key access key for that account
  - terraform module (if not installed run following script)
    **guide** https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli



### Infrastructure Components

The Terraform configuration provisions the following resources:
- **SSH key**
  will be used in jenkins to perform remote executions and tasks.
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

- **ssh_key**  
  define how ssh_key is created and stored

### Outputs

Terraform exports the following outputs:
- **ssh_key_name**
  name of SSH key

- **ssh_private_key_path**
  path to ssh key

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

### Notes:
  - AMI and ssh key pair has to have unique names.
    - AMI is using name = var.ami_name != null ? var.ami_name : "ctf-vuln-ami-${timestamp()}" to remain unique
    - SSH key in lab scenario created to stream line the pipeline in real world scenario a ssh key would have been created manuelly as they are higly sensitive

### Deployment Instructions

To provision the infrastructure manually:

```bash
export AWS_ACCESS_KEY_ID=XXXX
export AWS_SECRET_ACCESS_KEY=XXXX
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

### Technical Requirements Fulfillment
  - provision working infrastracture
  - launching 3 EC2
  - outputs IP of machines
  - create AMI artifact and create instance from it as proof of concept
  - Modules are used in all infrastracture actions, SSH key module is used but not advisable to reuse as SSH keys are higly sesitive and should be hanled manually


#### references
https://developer.hashicorp.com/terraform
---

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

### Technical Requirements Fulfillment
  - Docker Image configured to be: ctfd/ctfd:latest
  - Docker is configured with docker run easier for simple applications with singke docker
  - Basic instructuions for initial admin setup s provided above
---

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

### Verification
  - it takes time to the CTFd docker to restarts
  - validate with either access http://<CTFd_IP>:8000 and verify reachability at /admin/validate. or send a get request.

### Technical Requirements Fulfillment
  - Plugin can use json file that passed from terraform
  - Plugin can read that file
  - the plugin checking SSH Handshake
  - GET http://>instanceIP>/admin/validate returns if SSH connection to <vuln.machine IP>is reachble or not, or if json is empty
---


# task 5 Jenkins Installation and setup
I chose to install jenkins on a EC2(ubuntu 22.04) for simplicity

## AWS Preparation (Pre-requisites)
Before running Terraform or Jenkins, you must manually prepare the AWS environment:
  - Create Key Pair: Create a .pem key pair (e.g., ctf-key.pem) in the AWS Console. This key is required to create an instance for the Jenkins
  - IAM user: to use terraform with same roles:
    - use the user for terraform or create a user for Jenkins
    - I used: AmazonEC2FullAccess, AmazonVPCFullAccess

### AWS configuration
  - launch an instance with ubuntu
  - preferably with 4 GB of RAM or more
  - Disk of 50 GB is advisable
  - use the key pair you created as it is required
  - when creating machine add inbound access via port 8080 from desired destination in security group.

### Linux preperation and setup
  - Install Java
  ```
sudo apt update
sudo apt install fontconfig openjdk-21-jre
java -version
```
  - long term support release
  ```
  sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc \
  https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc]" \
  https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt update
sudo apt install jenkins
```

### The package installation will:

  - Setup Jenkins as a daemon launched on start. Run systemctl cat jenkins for more details.

  - Create a ‘jenkins’ user to run this service.

  - Direct console log output to systemd-journald. Run journalctl -u jenkins.service if you are troubleshooting Jenkins.

  - Populate /lib/systemd/system/jenkins.service with configuration parameters for the launch, e.g JENKINS_HOME

  - Set Jenkins to listen on port 8080. Access this port with your browser to start configuration.

  - to set start at boot and run as a service manually

    - to do it manually:
  ```
  sudo systemctl start jenkins
  sudo systemctl enable jenkins
  ```

### Jenkins Setup
You can now access Jenkins via http://<Jenkins_IP>:8080
 - to access the Jenkins UI for the first time you need to enter the password it can be accessed via running
 ```
 sudo cat /var/lib/jenkins/secrets/initialAdminPassword
 ```
  - then choose Install suggested plugins
  - create the first admin account or skip and continue as admin
  - customize the Jenkins URL or leave as is

### Jenkins preperation
before running the task we have to enter the aws key in prerequisite and install and configure Terraform plugin
  - entring the aws key:
    - go to manage>Credntials>SYstem>global credntials>adding some credentials/ add credentials
    - choose Secret text
      - enter the aws access key as secret and name it **aws-access-key**
      - enter the aws secret access key as another secret and name it **aws-secret-key** 
infrastracture
  - installing terraform
    - go to manage>Plugins>available Plugins
      - install terraform Plugin
    - go to manage>tools>terraform
      - Add Terraform
      - name it **terraform** same as in Jenkinsfile
      - choose Version <latest> linux (amd64) I chose 51203

Note: if secrets or tool is named in correctly Jenkins file couldn't run the Pipeline with terraform  

### Pipeline creation
we will create a SCM pipeline to access this repository Jenkinsfile
  - create a job and name it
  - I chose pipeline
  - you don't need to tick This project is parameterized the Jenkins file will do it after first run
  - choose Pipeline script from SCM
  - Git
  - enter this repository url https://gitlab.com/NoamY1/task.git
  - change branch Specifier to */main

### Note: Actual build will be overviewed in next task

#### references
https://www.jenkins.io/doc/book/installing/linux/


### Technical Requirements Fulfillment
  - jenkins runs as aservice
  - Automatically starts on boot
  - Pipeline code stored in this Git repository
---

# Task 6 Build Automation
The automation is a Declarative Pipeline. This pipeline ensures that every deployment is repeatable, documented, and version-controlled.

### The pipeline Architecture
The pipeline is designed with chronological flow, that assure the Infrastracture is fully ready before the application deployment begin, SSH key is created in the pipeline to streamline the pipeline setup instead of setting them in aws and transferring them to Jenkins.

| Stage          | Logic (Groovy/Bash)                         | Purpose                                                      |
|----------------|--------------------------------------------|--------------------------------------------------------------|
| Infrastructure | `terraform apply -auto-approve`            | Provisions VPC, Security Groups, and EC2s, SSH key                  |
| Output Capture | `env.VULN_IP = sh(...)`                     | Programmatically extracts the dynamic AWS IP addresses.    |
| Data Handshake | `sh "echo '{...}' > config.json"`           | Injects the Terraform data into the Python plugin's configuration. |
| Deployment     | `scp & ssh`                                 | **uses the SSH key** Pushes the code to the production host and triggers the Docker setup. |
| Cleanup        | `params.DESTROY_INFRA`                      | Conditional teardown based on user input.                   |

### Implementation Highlights
  - Automated SSH Key Management: To streamline the setup, the pipeline generates a temporary SSH key pair within the Terraform run. This key is used by Jenkins to authenticate with the CTFd host, removing the need for pre-configured manual keys.
  - Failure Handling: The pipeline includes error blocks. If the Terraform output returns an empty string for an IP, the pipeline throws a clear exception in the Jenkins console, facilitating rapid debugging.
  - Environment Synchronization: We use Groovy's env object to pass data between stages, ensuring the Deployment stage knows exactly which IP the Infrastructure stage just created.
### Deployment Instructions
  - build choose build now on first run
  - from the next run it is named build with paramaters
  - validate:
    - you can validate CTFd deployment and acceability to vulnerable machine via http://<CTFd_IP>:8000 and verify reachability at /admin/validate.
    - Pipeline verifies that vulnerability can be exploited

### Technical Requirements Fulfillment
  - checkout repository is done via Jenkins SCM
  - Terraform execution
    - Infrastracture is provisioned
    - vulnerable instance is deployed
    - AMI created + Instnace deployed from it is deployed 
    - CTFd instance deployed with basic docker config
  - passing the  Terraform outputs to CTFd
    - #optional using validate script to see if machine is vulnerable
    - catching the relevant outputs in Json
    - transfering with the plugin to the CTFd Instance and redploying the CTFd docker
  Terrafoem destory runs as always when parameter DESTROY_INFRA is triggerd
  - clear logs and errors

---

# Deliverables
| Deliverable | Location / Folder | Notes |
|------------|-----------------|------|
| Bash script | `bash/` | All relevant scripts go here |
| Terraform code for AWS | `terraform/` | Contains all Terraform configuration for AWS resources |
| CTFd plugin source code | `ctfd/plugin/reachability_validator/` | Plugin to extend CTFd functionality |
| Jenkins pipeline | Root directory (`Jenkinsfile`) | CI/CD pipeline definition |
| README | Root directory (`README.md`) | Documentation and instructions |

















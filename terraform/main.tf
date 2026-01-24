provider "aws" {
  region = var.aws_region
}

terraform {
  required_providers {
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

# Generate SSH key pair
resource "tls_private_key" "ctf_ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Save private key locally (for Jenkins / ops access)
resource "local_sensitive_file" "ctf_private_key" {
  filename        = pathexpand(var.ssh_private_key_path)
  content         = tls_private_key.ctf_ssh_key.private_key_pem
  file_permission = "600"
}

# Register public key in AWS
resource "aws_key_pair" "ctf_key_pair" {
  key_name   = var.ssh_key_name
  public_key = tls_private_key.ctf_ssh_key.public_key_openssh
}
# Base Ubuntu 22.04 AMI (used for first build)
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# Create networking
module "networking" {
  source       = "./modules/networking"
  name         = "ctf"
  vpc_cidr     = "10.0.0.0/16"
  subnet_cidr  = "10.0.1.0/24"
}

# Security Groups

# SG for vulnerable EC2
module "vuln_sg" {
  source       = "./modules/sg"
  name         = "ctf-vuln-sg"
  vpc_id       = module.networking.vpc_id
  ingress_rules = [
    { from_port = 22, to_port = 22, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] },
    { from_port = -1, to_port = -1, protocol = "icmp", cidr_blocks = ["0.0.0.0/0"] }
  ]
}

# SG for CTFd EC2
module "ctfd_sg" {
  source = "./modules/sg"
  name   = "ctfd-sg"
  vpc_id = module.networking.vpc_id

  ingress_rules = [
    { from_port = 22,   to_port = 22,   protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] },   # SSH
    { from_port = 8000, to_port = 8000, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] },   # CTFd web UI
    { from_port = -1,   to_port = -1,   protocol = "icmp", cidr_blocks = ["0.0.0.0/0"] }   # ICMP
  ]
}

# Vulnerable EC2 instance
module "ctf_instance" {
  source            = "./modules/ec2_instance"
  name              = "ctf-vuln"
  ami               = data.aws_ami.ubuntu.id
  instance_type     = "t3.small"
  subnet_id         = module.networking.subnet_id
  security_group_id = module.vuln_sg.id
  user_data         = file("${path.root}/bash/setup_vuln.sh")
  key_name          = aws_key_pair.ctf_key_pair.key_name
}

# Create AMI from vuln instance
module "ctf_ami" {
  source              = "./modules/ami"
  source_instance_id  = module.ctf_instance.instance_id
  ami_name            = "ctf-vuln-ami"
  description         = "CTF vulnerable Ubuntu 22.04 image with sudo find misconfig"

  tags = {
    Environment = "ctf"
    Role        = "vulnerable-target"
  }

  depends_on = [module.ctf_instance]
}

# Deploy EC2 from created AMI
module "ctf_instance_from_ami" {
  source             = "./modules/ec2_instance"
  name               = "ctf-vuln-from-ami"
  ami                = module.ctf_ami.ami_id
  instance_type      = "t3.small"
  subnet_id          = module.networking.subnet_id
  security_group_id  = module.vuln_sg.id
  key_name          = aws_key_pair.ctf_key_pair.key_name
}

module "ctfd_instance" {
  source            = "./modules/ec2_instance"
  name              = "ctfd-instance"
  ami               = data.aws_ami.ubuntu.id
  instance_type     = "t3.small"
  subnet_id         = module.networking.subnet_id
  security_group_id = module.ctfd_sg.id
  key_name          = aws_key_pair.ctf_key_pair.key_name
  user_data         = file("${path.root}/bash/docker_run.sh")
}
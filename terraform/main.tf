provider "aws" {
  region = var.aws_region
}

# -------------------------
# Base Ubuntu AMI
# -------------------------
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# -------------------------
# Networking: VPC + Subnet + IGW + routing
# -------------------------
module "networking" {
  source       = "./modules/networking"
  name         = "ctf"
  vpc_cidr     = "10.0.0.0/16"
  subnet_cidr  = "10.0.1.0/24"
}

# -------------------------
# Security Groups
# -------------------------

# SG for vulnerable EC2
module "vuln_sg" {
  source       = "./modules/security_group"
  name         = "ctf-vuln-sg"
  vpc_id       = module.networking.vpc_id
  ingress_rules = [
    { from_port = 22, to_port = 22, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] },
    { from_port = -1, to_port = -1, protocol = "icmp", cidr_blocks = ["0.0.0.0/0"] }
  ]
}

# SG for CTFd EC2
module "ctfd_sg" {
  source       = "./modules/security_group"
  name         = "ctf-ctfd-sg"
  vpc_id       = module.networking.vpc_id
  ingress_rules = [
    { from_port = 8000, to_port = 8000, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] }
  ]
}

# -------------------------
# Vulnerable EC2
# -------------------------
module "ctf_instance" {
  source            = "./modules/ec2_instance"
  name              = "ctf-vuln"
  ami               = data.aws_ami.ubuntu.id
  instance_type     = "t3.small"
  subnet_id         = module.networking.subnet_id
  security_group_id = module.vuln_sg.id
  user_data         = file("${path.root}/bash/setup_vuln.sh")
}

# -------------------------
# CTFd EC2
# -------------------------
module "ctfd_instance" {
  source            = "./modules/ec2_instance"
  name              = "ctfd-server"
  ami               = data.aws_ami.ubuntu.id
  instance_type     = "t3.small"
  subnet_id         = module.networking.subnet_id
  security_group_id = module.ctfd_sg.id
  user_data         = file("${path.root}/bash/setup_ctfd.sh")
}

# -------------------------
# Outputs
# -------------------------
output "vuln_instance_ip" {
  description = "Public IP of the vulnerable EC2"
  value       = module.ctf_instance.public_ip
}

output "ctfd_instance_ip" {
  description = "Public IP of the CTFd server"
  value       = module.ctfd_instance.public_ip
}

output "vuln_sg_id" {
  description = "Security Group ID for vulnerable EC2"
  value       = module.vuln_sg.id
}

output "ctfd_sg_id" {
  description = "Security Group ID for CTFd EC2"
  value       = module.ctfd_sg.id
}

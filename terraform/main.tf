provider "aws" {
  region = var.aws_region
}


data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}
locals {
  sg_configs = {
    vuln = {
      name = "ctf-vuln-sg"
      ingress_rules = [
        { from_port = 22, to_port = 22, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] },
        { from_port = -1, to_port = -1, protocol = "icmp", cidr_blocks = ["0.0.0.0/0"] }
      ]
    }
    ctfd = {
      name = "ctf-ctfd-sg"
      ingress_rules = [
        { from_port = 8000, to_port = 8000, protocol = "tcp", cidr_blocks = ["0.0.0.0/0"] }
      ]
    }
  }
}

module "networking" {
  source       = "./modules/networking"
  name         = "ctf"
  vpc_cidr     = "10.0.0.0/16"
  subnet_cidr  = "10.0.1.0/24"
}


module "sg" {
  source   = "./modules/sg"
  for_each = local.sg_configs

  name          = each.value.name
  vpc_id        = module.networking.vpc_id
  ingress_rules = each.value.ingress_rules
}


module "ctf_instance" {
  source            = "./modules/ec2_instance"
  name              = "ctf-vuln"
  ami               = data.aws_ami.ubuntu.id
  instance_type     = "t3.small"
  subnet_id         = module.networking.subnet_id
  security_group_id = module.vuln_sg.id
  user_data         = file("${path.root}/bash/setup_vuln.sh")
}


module "ctfd_instance" {
  source            = "./modules/ec2_instance"
  name              = "ctfd-server"
  ami               = data.aws_ami.ubuntu.id
  instance_type     = "t3.small"
  subnet_id         = module.networking.subnet_id
  security_group_id = module.ctfd_sg.id
  user_data         = file("${path.root}/bash/setup_ctfd.sh")
}

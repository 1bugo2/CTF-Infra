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
module "networking" {
  source     = "./modules/networking"
  name       = "ctf"
  vpc_cidr   = "10.0.0.0/16"
  subnet_cidr= "10.0.1.0/24"
}

module "ctf_instance" {
  source          = "./modules/ec2_instance"
  name            = "ctf-vuln"
  ami             = data.aws_ami.ubuntu.id
  instance_type   = "t3.micro"
  subnet_id       = module.networking.subnet_id
  security_group_id = module.networking.security_group_id
  key_name        = var.key_name
  user_data = file("${path.root}/bash/setup_vuln.sh")
}
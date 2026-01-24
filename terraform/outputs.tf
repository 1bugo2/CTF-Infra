output "ssh_private_key_path" {
  description = "Path to the generated private SSH key"
  value       = pathexpand(var.ssh_private_key_path)
}

output "ssh_key_name" {
  description = "AWS key pair name used by EC2"
  value       = aws_key_pair.ctf_key_pair.key_name
}

output "ctf_instance_id" {
  description = "EC2 Instance ID of the vulnerable CTF target"
  value       = module.ctf_instance.instance_id
}

output "ctf_instance_public_ip" {
  description = "Public IP of the vulnerable CTF EC2 instance"
  value       = module.ctf_instance.public_ip
}

output "vpc_id" {
  description = "ID of the VPC created for the CTF environment"
  value       = module.networking.vpc_id
}

output "subnet_id" {
  description = "Subnet ID where the EC2 instance is deployed"
  value       = module.networking.subnet_id
}

output "vuln_security_group_id" {
  description = "Security group ID applied to the EC2 instance"
  value       = module.vuln_sg.id
}


output "ctfd_security_group_id" {
  description = "Security group ID applied to the EC2 instance"
  value       = module.ctfd_sg.id
}


output "ctf_instance_from_ami_id" {
  description = "EC2 Instance ID of the copy of vulnerable CTF target"
  value       = module.ctf_instance_from_ami.instance_id
}

output "ctf_instance_from_ami_public_ip" {
  description = "Public IP of the copy of vulnerable CTF EC2 instance"
  value       = module.ctf_instance_from_ami.public_ip
}

output "ctf_instance_from_ami_id" {
  description = "EC2 Instance ID of the copy of vulnerable CTF target"
  value       = module.ctfd_instance.instance_id
}

output "ctfd_instance_public_ip" {
  description = "Public IP of the copy of vulnerable CTF EC2 instance"
  value       = module.ctfd_instance.public_ip
}

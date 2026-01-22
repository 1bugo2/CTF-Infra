# ===== EC2 instance outputs =====

output "ctf_instance_id" {
  description = "EC2 Instance ID of the vulnerable CTF target"
  value       = module.ctf_instance.instance_id
}

output "ctf_instance_public_ip" {
  description = "Public IP of the vulnerable CTF EC2 instance"
  value       = module.ctf_instance.public_ip
}

# ===== Networking outputs =====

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
  value       = module.vuln_sg.security_group_id
}

output "ctfd_instance_ip" {
  value = module_instance.ctfd.public_ip
}
output "ctfd_security_group_id" {
  description = "Security group ID applied to the EC2 instance"
  value       = module.ctfd_sg.security_group_id
}
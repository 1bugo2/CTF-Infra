# ===== EC2 instance outputs =====

output "ctf_instance_id" {
  description = "EC2 Instance ID of the vulnerable CTF target"
  value       = module.ctf_instance.instance_id
}

output "ctf_instance_public_ip" {
  description = "Public IP of the vulnerable CTF EC2 instance"
  value       = module.ctf_instance.public_ip
}

# Optional: private IP if needed
output "ctf_instance_private_ip" {
  description = "Private IP of the vulnerable CTF EC2 instance"
  value       = module.ctf_instance.private_ip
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

output "security_group_id" {
  description = "Security group ID applied to the EC2 instance"
  value       = module.networking.security_group_id
}
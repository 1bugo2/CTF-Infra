output "private_key_path" {
  description = "Local path where the private key is stored"
  value       = pathexpand(var.ssh_private_key_path)
}

output "aws_key_name" {
  description = "AWS key pair name"
  value       = aws_key_pair.ctf_key_pair.key_name
}

output "public_key" {
  description = "Public SSH key"
  value       = tls_private_key.ctf_ssh_key.public_key_openssh
}
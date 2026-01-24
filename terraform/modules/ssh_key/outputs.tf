# terraform/modules/ssh_key/outputs.tf

output "private_key_path" {
  description = "Local path of the private key"
  value       = local_sensitive_file.private_key.filename
}

output "aws_key_name" {
  description = "AWS key pair name"
  value       = aws_key_pair.this.key_name
}

output "public_key" {
  description = "Public key material"
  value       = tls_private_key.this.public_key_openssh
}
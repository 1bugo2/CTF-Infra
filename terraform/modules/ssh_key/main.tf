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
# terraform/modules/ssh_key/variables.tf

variable "ssh_key_name" {
  description = "Name for the AWS key pair"
  type        = string
}

variable "ssh_private_key_path" {
  description = "Local path to save private key"
  type        = string
}
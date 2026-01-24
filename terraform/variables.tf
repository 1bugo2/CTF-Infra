# AWS
variable "aws_region" {
  description = "AWS region to deploy resources in"
  type        = string
  default     = "us-east-1"
}
variable "ssh_key_name" {
  description = "Name of the AWS key pair"
  type        = string
  default     = "ctf-terraform-key"
}

variable "ssh_private_key_path" {
  description = "Local path to save the generated private key"
  type        = string
  default     = "~/.ssh/ctf-terraform.pem"
}
# EC2
variable "instance_type" {
  description = "EC2 instance type for the vulnerable target"
  type        = string
  default     = "t3.small"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "subnet_cidr" {
  description = "CIDR block for the subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "ctfd_plugin_path" {
  description = "Local path to the CTFd plugin folder"
  type        = string
  default     = "{$path.root}/ctfd_plugin"
}
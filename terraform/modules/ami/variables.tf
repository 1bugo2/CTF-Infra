variable "source_instance_id" {
  type        = string
  description = "EC2 instance ID to create AMI from"
}

variable "ami_name" {
  type        = string
  default     = null
  description = "Optional custom AMI name"
}

variable "description" {
  type        = string
  default     = "CTF vulnerable Ubuntu 22.04 image"
}

variable "tags" {
  type    = map(string)
  default = {}
}

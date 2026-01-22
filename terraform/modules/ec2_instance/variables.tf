variable "name" { type = string }
variable "ami" { type = string }
variable "instance_type" { type = string }
variable "subnet_id" { type = string }
variable "security_group_id" { type = string }
variable "user_data" {
  type        = string
  default     = null
  description = "Optional user_data script (used only for base instance build)"
}
variable "availability_zone" {
  description = "The availability zone to launch the EC2 in"
  type        = string
  default     = null
}
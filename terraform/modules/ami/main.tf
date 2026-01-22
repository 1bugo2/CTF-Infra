resource "aws_ami_from_instance" "this" {
  name               = var.ami_name != null ? var.ami_name : "ctf-vuln-ami-${timestamp()}"
  source_instance_id = var.source_instance_id
  description        = var.description

  tags = merge(
    {
      Name = "ctf-vuln-ami"
      Role = "ctf"
    },
    var.tags
  )
}

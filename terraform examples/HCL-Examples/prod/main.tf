resource "aws_instance" "vm_1" {

  ami             = var.ami
  instance_type   = var.instance
  key_name        = var.key
  security_groups = ["default"]
  tags = {
    Name = "LinuxVM"
  }
}
resource "aws_instance" "vm_1" {
  ami                         = "ami-01b6d88af12965bb6" # YOU CAN EDIT THIS
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_subnet_1.id
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true
  key_name                    = var.key_name # From variables.tf

  tags = {
    Name = "${local.name_prefix}-ec2"
  }
}

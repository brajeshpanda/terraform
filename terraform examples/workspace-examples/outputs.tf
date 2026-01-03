#################################
# EC2 Public IP Output
#################################
output "ec2_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.vm_1.public_ip
}

#################################
# VPC ID Output
#################################
output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.main.id
}

#################################
# Subnet ID Output
#################################
output "subnet_id" {
  description = "ID of the public subnet"
  value       = aws_subnet.public_subnet_1.id
}

#################################
# Security Group ID Output
#################################
output "security_group_id" {
  description = "ID of the Security Group assigned to EC2"
  value       = aws_security_group.ec2_sg.id
}

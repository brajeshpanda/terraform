output "public_ip" {
  value = aws_instance.vm_1.public_ip
}

output "private_ip" {
  value = aws_instance.vm_1.private_ip
}

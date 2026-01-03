resource "aws_vpc" "main" {
  cidr_block = var.cidr_vpc

  tags = {
    Name        = "${local.name_prefix}-vpc"
    Environment = var.env
  }
}

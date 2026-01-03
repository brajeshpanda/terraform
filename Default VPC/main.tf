terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region     = var.aws_region
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key
}

# Create default VPC
resource "aws_default_vpc" "main" {
  tags = {
    Name        = "Default VPC"
    Environment = "Production"
    CreatedBy   = "Terraform"
  }
}

# Get default subnets information
data "aws_availability_zones" "available" {
  state = "available"
}

# Output important information
output "vpc_id" {
  description = "ID of the default VPC"
  value       = aws_default_vpc.main.id
}

output "vpc_cidr_block" {
  description = "CIDR block of the default VPC"
  value       = aws_default_vpc.main.cidr_block
}

output "default_route_table_id" {
  description = "ID of the default route table"
  value       = aws_default_vpc.main.default_route_table_id
}

output "availability_zones" {
  description = "Available AZs in the region"
  value       = data.aws_availability_zones.available.names
}
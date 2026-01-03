# Terraform AWS Project (Full Files + Detailed Explanation)

This document includes **every Terraform file**, **its purpose**, **why it's used**, **what you can edit**, and **how it connects to the whole project**.

---
# 1. provider.tf (AWS Provider Configuration)
## Purpose
- Tells Terraform to use AWS.
- Sets the AWS region.
- Applies default tags automatically.

## What You Edit
- Region (optional)
- Project tag (optional)

## File
```tf
provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = "myproject"
      Environment = var.env
    }
  }
}
```
---
# 2. variables.tf (Input Variables)
## Purpose
- Declares all variables used across all files.
- Keeps configuration reusable for dev/qa/prod.

## What You Edit
- Key name if your key pair changes.
- Defaults if needed.

## File
```tf
variable "env" {
  description = "Environment name like dev, qa, stage, prod"
  type        = string
}

variable "cidr_vpc" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "project_name" {
  description = "Project prefix for naming"
  type        = string
  default     = "myproject"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "EC2 Key Pair for SSH"
  type        = string
  default     = "devops-livesession"
}

variable "db_username" {
  description = "RDS Master Username"
  type        = string
  default     = "admin"
}

variable "db_password" {
  description = "RDS Master Password"
  type        = string
  sensitive   = true
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "mydb"
}
```
---
# 3. locals.tf (Naming Convention)
## Purpose
- Creates a dynamic prefix for naming all AWS resources.
- Helps generate names like:
  - `myproject-dev-vpc`
  - `myproject-qa-ec2`

## File
```tf
locals {
  name_prefix = "${var.project_name}-${var.env}"
}
```
---
# 4. vpc.tf (Virtual Private Cloud)
## Purpose
- Creates the root private network in AWS.
- All other resources (subnet, EC2, RDS) use this VPC.

## What You Edit
- Nothing.

## File
```tf
resource "aws_vpc" "main" {
  cidr_block = var.cidr_vpc

  tags = {
    Name        = "${local.name_prefix}-vpc"
    Environment = var.env
  }
}
```
---
# 5. subnet.tf (Public Subnet)
## Purpose
- Creates a subnet inside the VPC.
- EC2 instance will live here.

## What You Edit
- Nothing.

## File
```tf
resource "aws_subnet" "public_subnet" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.cidr_vpc, 8, 1)
  map_public_ip_on_launch = true

  tags = {
    Name = "${local.name_prefix}-public-subnet"
  }
}
```
---
# 6. igw.tf (Internet Gateway)
## Purpose
- Allows internet access for public subnets.

## What You Edit
- Nothing.

## File
```tf
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.name_prefix}-igw"
  }
}
```
---
# 7. route-table.tf (Internet Routing)
## Purpose
- Creates route table for public traffic.
- Sends 0.0.0.0/0 traffic to Internet Gateway.

## File
```tf
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "${local.name_prefix}-public-rt"
  }
}

resource "aws_route_table_association" "public_assoc" {
  subnet_id      = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}
```
---
# 8. sg.tf (Security Group for EC2)
## Purpose
- Firewall rules for EC2 instance.
- Allows SSH from anywhere (only for testing).

## What You Edit
- Restrict SSH access for security.

## File
```tf
resource "aws_security_group" "ec2_sg" {
  name        = "${local.name_prefix}-ec2-sg"
  description = "Security group for EC2 instance"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-ec2-sg"
  }
}
```
---
# 9. ec2.tf (EC2 Instance)
## Purpose
- Creates EC2 VM in subnet.

## What You Edit
- AMI ID
- Key name if needed

## File
```tf
resource "aws_instance" "vm_1" {
  ami                         = "ami-01b6d88af12965bb6"
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public_subnet.id
  vpc_security_group_ids      = [aws_security_group.ec2_sg.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  tags = {
    Name = "${local.name_prefix}-ec2"
  }
}
```
---
# 10. s3.tf (S3 Bucket)
## Purpose
- Creates an S3 bucket for environment.

## What You Edit
- force_destroy (optional)

## File
```tf
resource "aws_s3_bucket" "main_bucket" {
  bucket        = "${local.name_prefix}-bucket"
  force_destroy = true

  tags = {
    Name = "${local.name_prefix}-bucket"
  }
}
```
---
# 11. rds-sg.tf (Security Group for RDS)
## Purpose
- Allows EC2 to connect to RDS.

## File
```tf
resource "aws_security_group" "rds_sg" {
  name        = "${local.name_prefix}-rds-sg"
  description = "Security group for RDS instance"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${local.name_prefix}-rds-sg"
  }
}
```
---
# 12. rds.tf (MySQL RDS Instance)
## Purpose
- Creates RDS in your VPC.

## File
```tf
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "${local.name_prefix}-db-subnet-group"
  subnet_ids = [aws_subnet.public_subnet.id]

  tags = {
    Name = "${local.name_prefix}-db-subnet-group"
  }
}

resource "aws_db_instance" "mysql" {
  identifier              = "${local.name_prefix}-rds"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0.35"
  instance_class          = "db.t3.micro"
  username                = var.db_username
  password                = var.db_password
  db_name                 = var.db_name
  skip_final_snapshot     = true
  publicly_accessible     = false
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name

  tags = {
    Name = "${local.name_prefix}-r


# Terraform AWS Project (Code Only, No Explanation)
# Full Project Structure + All Terraform Files + Commands

```
terraform-project/
├── provider.tf
├── variables.tf
├── locals.tf
├── vpc.tf
├── subnet.tf
├── igw.tf
├── route-table.tf
├── sg.tf
├── ec2.tf
├── s3.tf
├── rds-sg.tf
├── rds.tf
├── outputs.tf
├── input-dev.tfvars
├── input-qa.tfvars
└── input-prod.tfvars
```

---
# provider.tf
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
# variables.tf
```tf
variable "env" {
  type = string
}

variable "cidr_vpc" {
  type = string
}

variable "project_name" {
  type    = string
  default = "myproject"
}

variable "instance_type" {
  type    = string
  default = "t2.micro"
}

variable "key_name" {
  type    = string
  default = "devops-livesession"
}

variable "db_username" {
  type    = string
  default = "admin"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "db_name" {
  type    = string
  default = "mydb"
}
```

---
# locals.tf
```tf
locals {
  name_prefix = "${var.project_name}-${var.env}"
}
```

---
# vpc.tf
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
# subnet.tf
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
# igw.tf
```tf
resource "aws_internet_gateway" "igg" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.name_prefix}-igw"
  }
}
```

---
# route-table.tf
```tf
resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igg.id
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
# sg.tf (Security Group)
```tf
resource "aws_security_group" "ec2_sg" {
  name        = "${local.name_prefix}-ec2-sg"
  vpc_id      = aws_vpc.main.id
  description = "EC2 SG"

  ingress {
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
# ec2.tf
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
# s3.tf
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
# rds-sg.tf
```tf
resource "aws_security_group" "rds_sg" {
  name        = "${local.name_prefix}-rds-sg"
  vpc_id      = aws_vpc.main.id
  description = "RDS SG"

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
# rds.tf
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
    Name = "${local.name_prefix}-rds"
  }
}
```

---
# outputs.tf
```tf
output "ec2_public_ip" {
  value = aws_instance.vm_1.public_ip
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "subnet_id" {
  value = aws_subnet.public_subnet.id
}

output "security_group_id" {
  value = aws_security_group.ec2_sg.id
}
```

---
# input-dev.tfvars
```tf
env           = "dev"
project_name  = "myproject"
cidr_vpc      = "10.0.0.0/16"
instance_type = "t2.micro"
key_name      = "devops-livesession"

db_username   = "admin"
db_password   = "Admin@12345"
db_name       = "devdb"
```

# input-qa.tfvars
```tf
env           = "qa"
project_name  = "myproject"
cidr_vpc      = "10.1.0.0/16"
instance_type = "t2.small"
key


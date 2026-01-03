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

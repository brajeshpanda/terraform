#############################
# RDS Subnet Group
#############################
resource "aws_db_subnet_group" "db_subnet_group" {
  name = "${local.name_prefix}-db-subnet-group"
  subnet_ids = [
    aws_subnet.public_subnet_1.id,
    aws_subnet.public_subnet_2.id
  ]

  tags = {
    Name = "${local.name_prefix}-db-subnet-group"
  }
}

#############################
# RDS Instance
#############################
resource "aws_db_instance" "mysql" {
  identifier          = "${local.name_prefix}-rds"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0.39"
  instance_class      = "db.t3.micro"
  username            = var.db_username
  password            = var.db_password
  db_name             = var.db_name
  skip_final_snapshot = true
  publicly_accessible = false

  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.db_subnet_group.name

  tags = {
    Name = "${local.name_prefix}-rds"
  }
}

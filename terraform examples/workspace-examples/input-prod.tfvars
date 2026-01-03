#################################
# ENVIRONMENT DETAILS
#################################
env          = "prod"
project_name = "myproject"

#################################
# VPC CIDR RANGE
#################################
cidr_vpc = "10.2.0.0/16"

#################################
# EC2 CONFIG
#################################
instance_type = "t3.medium" # production-ready
key_name      = "devops-livesession"

#################################
# RDS CONFIG
#################################
db_username = "admin"
db_password = "Admin@Prod12345" # strong password
db_name     = "proddb"

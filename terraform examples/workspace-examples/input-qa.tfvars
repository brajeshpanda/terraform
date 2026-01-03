#################################
# ENVIRONMENT DETAILS
#################################
env          = "qa"
project_name = "myproject"

#################################
# VPC CIDR RANGE
#################################
cidr_vpc = "10.1.0.0/16"

#################################
# EC2 CONFIG
#################################
instance_type = "t2.small"
key_name      = "devops-livesession"

#################################
# RDS CONFIG
#################################
db_username = "admin"
db_password = "Admin@Qa123" # separate from dev
db_name     = "qadb"

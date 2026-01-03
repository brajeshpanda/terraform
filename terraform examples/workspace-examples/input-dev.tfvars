#################################
# ENVIRONMENT DETAILS
#################################
env          = "dev"
project_name = "myproject"

#################################
# VPC CIDR RANGE
#################################
cidr_vpc = "10.0.0.0/16"

#################################
# EC2 CONFIG
#################################
instance_type = "t2.micro" # free tier
key_name      = "devops-livesession"

#################################
# RDS CONFIG
#################################
db_username = "admin"
db_password = "MyPassw0rd1234" # change in real production
db_name     = "devdb"

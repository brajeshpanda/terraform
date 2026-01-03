variable "ami" {
  description = "amazom machine id"
  type        = string
  default     = "ami-01b6d88af12965bb6"
}

variable "instance" {
  description = "type of instance"
  type        = string
  default     = "t2.micro"
}

variable "key" {
  description = "key pair for ssh connection"
  type        = string
  default     = "devops-livesession"
}

variable "instance_name" {
  description = "Tag name for ec2 Instance"
  type        = string
  default     = "virtualmachine"
}
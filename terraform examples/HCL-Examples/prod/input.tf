variable "ami" {
  description = "amazom machine id"
  default     = "ami-01b6d88af12965bb6"
}

variable "instance" {
  description = "type of instance"
  default     = "t2.micro"
}

variable "key" {
  description = "key pair for ssh connection"
  default     = "devops-livesession"
}
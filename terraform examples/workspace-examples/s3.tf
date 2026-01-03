#############################
# Random Suffix for Bucket
#############################
resource "random_string" "rand" {
  length  = 8
  special = false
  upper   = false
}

#############################
# S3 Bucket
#############################
resource "aws_s3_bucket" "brajesh1011" {
  bucket        = "${local.name_prefix}-bucket-${random_string.rand.id}"
  force_destroy = true

  tags = {
    Name = "${local.name_prefix}-bucket"
  }
}

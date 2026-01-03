# Create the S3 bucket
resource "aws_s3_bucket" "example" {
  bucket = "brajesh-bucket-2" # unique name
  acl    = "private"

  tags = {
    Name        = "terraform-s3-example"
    Environment = "dev"
  }
}

# Enable versioning using the separate resource (avoids deprecated warning)
resource "aws_s3_bucket_versioning" "example" {
  bucket = aws_s3_bucket.example.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Block all public access for security
resource "aws_s3_bucket_public_access_block" "example" {
  bucket                  = aws_s3_bucket.example.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
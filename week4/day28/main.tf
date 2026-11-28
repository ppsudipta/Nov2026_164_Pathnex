provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "BadBucket" {
  bucket = "pathnex-bucket-sudipta-164"

  tags = {
    Name = "PathnexBucket"
  }
}

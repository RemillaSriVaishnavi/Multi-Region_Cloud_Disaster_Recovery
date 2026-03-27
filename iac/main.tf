provider "aws" {
  access_key                  = "test"
  secret_key                  = "test"
  region                      = "us-east-1"

  s3_use_path_style           = true

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true  

  endpoints {
    s3 = "http://localhost:4566"
  }
}

# -------------------------------
# PRIMARY BUCKET
# -------------------------------
resource "aws_s3_bucket" "primary_bucket" {
  bucket = "my-primary-bucket"
}

# -------------------------------
# DR BUCKET
# -------------------------------
resource "aws_s3_bucket" "dr_bucket" {
  bucket = "my-dr-bucket"
}

# -------------------------------
# OUTPUTS
# -------------------------------
output "primary_bucket_name" {
  value = aws_s3_bucket.primary_bucket.bucket
}

output "dr_bucket_name" {
  value = aws_s3_bucket.dr_bucket.bucket
}
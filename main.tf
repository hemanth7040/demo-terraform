terraform {
  required_version = ">= 1.11"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }

  # The state bucket must already exist (created by the bootstrap folder).
  # Backend values cannot use variables.
  backend "s3" {
    bucket       = "demo-backend-terraform-1234"
    key          = "demo-terraform/terraform.tfstate"
    region       = "ap-south-2"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-south-2"
}

variable "bucket_name" {
  type        = string
  description = "Globally unique name for the demo bucket (must differ from the state bucket)"
  default     = "hemanth-application"
}

resource "aws_s3_bucket" "demo" {
  #checkov:skip=CKV_AWS_18:access logging not needed for a practice bucket
  #checkov:skip=CKV_AWS_144:cross-region replication not needed for practice
  #checkov:skip=CKV_AWS_145:default SSE is enough for practice, KMS key not required
  #checkov:skip=CKV2_AWS_61:lifecycle rules not needed for practice
  #checkov:skip=CKV2_AWS_62:event notifications not needed for practice

  bucket = var.bucket_name

  tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
    Branch      = "test-change-production-branch"
  }
}

resource "aws_s3_bucket_versioning" "demo" {
  bucket = aws_s3_bucket.demo.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "demo" {
  bucket = aws_s3_bucket.demo.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "demo" {
  bucket = aws_s3_bucket.demo.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "bucket_arn" {
  value = aws_s3_bucket.demo.arn
}

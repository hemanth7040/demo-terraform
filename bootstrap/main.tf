# Bootstrap: creates the S3 bucket that stores Terraform state for other projects.
# Run this ONCE, locally, with local state. The main project then points its backend at this bucket.

terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-2"
}

variable "state_bucket_name" {
  type        = string
  description = "Globally unique name for the Terraform state bucket"
  default     = "demo-backend-terraform-1234"
}

resource "aws_s3_bucket" "state" {
  #checkov:skip=CKV_AWS_18:access logging not needed for a practice bucket
  #checkov:skip=CKV_AWS_144:cross-region replication not needed for practice
  #checkov:skip=CKV_AWS_145:default SSE is enough for practice, KMS key not required
  #checkov:skip=CKV2_AWS_61:lifecycle rules not needed for practice
  #checkov:skip=CKV2_AWS_62:event notifications not needed for practice

  bucket = var.state_bucket_name

  tags = {
    Purpose   = "terraform-state"
    ManagedBy = "terraform-bootstrap"
  }

  # Protects the state bucket from accidental deletion.
  # Remove this line only when you really want to destroy the bucket.
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Deny any request that does not use HTTPS
data "aws_iam_policy_document" "state" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]

    resources = [
      aws_s3_bucket.state.arn,
      "${aws_s3_bucket.state.arn}/*",
    ]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "state" {
  bucket = aws_s3_bucket.state.id
  policy = data.aws_iam_policy_document.state.json

  depends_on = [aws_s3_bucket_public_access_block.state]
}

output "state_bucket_name" {
  value = aws_s3_bucket.state.id
}

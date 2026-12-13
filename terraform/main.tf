terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  env = terraform.workspace
}

# 1. Unique suffix for S3 bucket name
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# 2. S3 Bucket for Static Website
resource "aws_s3_bucket" "website_bucket" {
  bucket        = "${var.project_name}-${local.env}-${random_id.bucket_suffix.hex}"
  force_destroy = true

  tags = {
    Project     = var.project_name
    Environment = local.env
    ManagedBy   = "Terraform"
  }
}

# 3. Allow Public Read Policy (Required when hosting directly from S3 without CloudFront)
resource "aws_s3_bucket_public_access_block" "website_pab" {
  bucket = aws_s3_bucket.website_bucket.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false # Allows read-only public bucket policy
  restrict_public_buckets = false
}

# 4. Enable S3 Static Website Hosting
resource "aws_s3_bucket_website_configuration" "website_config" {
  bucket = aws_s3_bucket.website_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "index.html"
  }
}

# 5. Read-Only Public Bucket Policy (Users can ONLY view files, never edit/delete)
resource "aws_s3_bucket_policy" "public_read_policy" {
  depends_on = [aws_s3_bucket_public_access_block.website_pab]
  bucket     = aws_s3_bucket.website_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.website_bucket.arn}/*"
      }
    ]
  })
}
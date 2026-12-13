variable "aws_region" {
  description = "AWS region for S3 buckets"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Base name for resources"
  type        = string
  default     = "cloudpulse-site"
}

variable "github_repo" {
  description = "nitinjaiswal02/cloudpulse-cicd"
  type        = string
}
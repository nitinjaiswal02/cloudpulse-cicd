output "environment" {
  value = terraform.workspace
}

output "s3_bucket_name" {
  value = aws_s3_bucket.website_bucket.id
}

output "website_live_url" {
  value = "http://${aws_s3_bucket_website_configuration.website_config.website_endpoint}"
}

# output "github_oidc_role_arn" {
#   value = terraform.workspace == "dev" ? aws_iam_role.github_actions_role[0].arn : "See dev workspace output"
# }
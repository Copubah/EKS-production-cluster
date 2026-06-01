output "role_arn" {
  description = "IAM role ARN for the Kubernetes service account."
  value       = aws_iam_role.this.arn
}

output "policy_arn" {
  description = "IAM policy ARN attached to the IRSA role."
  value       = aws_iam_policy.this.arn
}

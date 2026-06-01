locals {
  issuer_host_path = replace(var.oidc_provider_url, "https://", "")
  subject          = "system:serviceaccount:${var.namespace}:${var.service_account_name}"
}

resource "aws_iam_policy" "this" {
  name        = var.name
  description = "Permissions for ${local.subject}"
  policy      = var.policy_json
  tags        = var.tags
}

resource "aws_iam_role" "this" {
  name                 = var.name
  permissions_boundary = var.permissions_boundary_arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = var.oidc_provider_arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.issuer_host_path}:aud" = "sts.amazonaws.com"
          "${local.issuer_host_path}:sub" = local.subject
        }
      }
    }]
  })

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "this" {
  role       = aws_iam_role.this.name
  policy_arn = aws_iam_policy.this.arn
}

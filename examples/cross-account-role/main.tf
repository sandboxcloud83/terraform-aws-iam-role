data "aws_ssm_parameter" "auditor_account_id" {
  name = "/accounts/auditing/id" 
}

locals {
  versatile_assume_role_policy = {
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com",
          AWS     = "arn:aws:iam::${data.aws_ssm_parameter.auditor_account_id.value}:role/AuditorRole"
        }
      }
    ]
  }
}

module "secure_cross_account_role" {
  source = "../../"
  name = "target-app-role-for-auditing"
  assume_role_policy_document = local.versatile_assume_role_policy
  aws_managed_policy_arns = toset([
    "arn:aws:iam::aws:policy/ReadOnlyAccess"
  ])
  tags = {
    Purpose   = "Application role with cross-account audit access",
    Sensitive = "false"
  }
}
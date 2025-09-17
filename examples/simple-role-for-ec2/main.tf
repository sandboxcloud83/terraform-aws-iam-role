locals {
  ssm_policy_document = jsondecode(file("${path.module}/policies/ssm-reader.json"))

  ec2_assume_role_policy = {
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  }
}

module "iam_role_ec2_s3_reader" {
  source = "../../"

  name = "ec2-s3-reader-role-example"

  assume_role_policy_document = local.ec2_assume_role_policy

  aws_managed_policy_arns = toset([
    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
  ])

  inline_policies = {
    "ssm-read-specific-parameter" = local.ssm_policy_document
  }

  tags = {
    Purpose = "EC2 instance role"
  }
}

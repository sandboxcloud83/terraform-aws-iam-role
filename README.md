# Terraform AWS IAM Role Module

This Terraform module (a "brick") facilitates the creation and management of AWS Identity and Access Management (IAM) roles. It is designed to be flexible and secure, allowing for the definition of complex trust policies and the attachment of permissions via both AWS managed policies and inline policies.

This module adheres to the best practices of our Managed Service Provider (MSP), including a comprehensive validation pipeline and support for advanced use cases like cross-account roles.

## ✨ Features

-   Create an IAM role with a custom name and tags.
-   Support for complex trust policies (`Assume Role Policy`) with multiple principals (services, role ARNs, etc.).
-   Dynamically attach multiple **AWS Managed Policies** (`aws_managed_policy_arns`).
-   Dynamically attach multiple **Inline Policies** (`inline_policies`).
-   Decouples policy definitions, allowing them to be managed in external `.json` files for improved clarity and security.

##  Usage Examples

Below are several examples of how to use this module.

### Example 1: Basic Role for an AWS Service (EC2)

This is the most common use case: creating a role that can be assumed by an EC2 instance to grant it read-only permissions for S3.

```hcl
module "ec2_s3_reader_role" {
  source = "./modules/terraform-aws-iam-role" // or the path to your module

  name = "my-app-ec2-s3-reader-role"

  // Trust policy that allows the EC2 service to assume this role
  assume_role_policy_document = {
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

  // Permissions: Attach an AWS managed policy
  aws_managed_policy_arns = toset([
    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
  ])

  tags = {
    Project   = "MyWebApp"
    ManagedBy = "Terraform"
  }
}
```
***

### Block 5: Example 2 - Cross-Account Role

```markdown
### Example 2: Cross-Account Role with an External Policy

This example creates a role in `Account A` that can be assumed by a specific role (`AuditorRole`) from `Account B`. The permissions policy is read from an external `.json` file, and the sensitive account ID is fetched from SSM Parameter Store.

📁 **File Structure:**
.
├── main.tf
└── policies/
└── read-only-billing.json

📄 **policies/read-only-billing.json**:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "ce:GetCostAndUsage",
                "aws-portal:ViewBilling"
            ],
            "Resource": "*"
        }
    ]
}
```

# Securely fetch the Account ID from SSM
```hcl
data "aws_ssm_parameter" "auditor_account_id" {
  name = "/accounts/auditing/id"
}
```

# Read the permissions policy from the JSON file
```hcl
locals {
  billing_policy = jsondecode(file("${path.module}/policies/read-only-billing.json"))
}

module "cross_account_billing_role" {
  source = "./modules/terraform-aws-iam-role"
  name = "central-billing-reader-role"

  // Trust policy to allow access from another account
  assume_role_policy_document = {
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          AWS = "arn:aws:iam::${data.aws_ssm_parameter.auditor_account_id.value}:role/AuditorRole"
        }
      }
    ]
  }

  // Attach the policy read from the .json file
  inline_policies = {
    "ReadOnlyBillingAccess" = local.billing_policy
  }

  tags = {
    Purpose   = "Cross-Account Auditing"
    ManagedBy = "Terraform"
  }
}
```

### Requirements, Inputs, and Outputs

## Requirements

| Name      | Version |
| --------- | ------- |
| terraform | >= 1.0  |
| aws       | ~> 5.0  |

## Providers

| Name | Version |
| ---- | ------- |
| aws  | ~> 5.0  |

## Inputs

| Name                          | Description                                                                  | Type         | Default | Required |
| ----------------------------- | ---------------------------------------------------------------------------- | ------------ | ------- | :------: |
| `name`                        | The name of the IAM role.                                                    | `string`     | n/a     |   yes    |
| `assume_role_policy_document` | A Terraform map representing the IAM trust policy document.                  | `any`        | n/a     |   yes    |
| `aws_managed_policy_arns`     | A list of ARNs for AWS managed policies to attach to the role.               | `set(string)`| `[]`    |    no    |
| `inline_policies`             | A map of HCL objects representing inline policies. The key is the policy name. | `map(any)`   | `{}`    |    no    |
| `tags`                        | A map of tags to assign to the role.                                         | `map(string)`| `{}`    |    no    |

## Outputs

| Name        | Description                                  |
| ----------- | -------------------------------------------- |
| `role_arn`  | The Amazon Resource Name (ARN) of the role.  |
| `role_name` | The name of the role.                        |
| `role_id`   | The stable and unique string identifying the role. |

## License

This module is licensed under the Mozilla Public License 2.0. See the `LICENSE` file for more details.

## References

This module is a high-level abstraction designed to simplify and standardize the use of foundational IAM resources provided by the official HashiCorp AWS provider. The module's construction and logic are based on the following documentation:

-   **Core Resource:** [aws_iam_role](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role)
-   **Attachment Resources:** [aws_iam_role_policy_attachment](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) and [aws_iam_role_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy)
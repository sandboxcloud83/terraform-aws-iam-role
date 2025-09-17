variable "name" {
  description = "The name of the IAM role."
  type        = string
}

variable "assume_role_policy_document" {
  description = "A Terraform map that represents the IAM trust policy document."
  type        = any
}

variable "aws_managed_policy_arns" {
  description = "A list of ARNs for AWS managed policies to attach to the role."
  type        = set(string)
  default     = []
}

variable "inline_policies" {
  description = "A map of Terraform maps representing inline policies. The key is the policy name."
  type        = map(any)
  default     = {}
}

variable "tags" {
  description = "A map of tags to assign to the role."
  type        = map(string)
  default     = {}
}

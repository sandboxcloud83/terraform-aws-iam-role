resource "aws_iam_role" "this" {
  name               = var.name
  assume_role_policy = jsonencode(var.assume_role_policy_document)
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "aws_managed" {
  for_each = var.aws_managed_policy_arns

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "inline" {
  for_each = var.inline_policies

  name   = each.key
  role   = aws_iam_role.this.id
  policy = jsonencode(each.value)
}

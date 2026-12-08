# 5,000 creates whose addresses alone are over the GitHub limit, so Scalr prepares only the
# 5 rows it shows and skips the full render.
terraform {
  required_version = ">= 1.5.0"
}

locals {
  stage = "base"
}

resource "terraform_data" "pr_comment_size_limit_huge_plan_resource_with_long_name_pad0" {
  count = local.stage == "base" ? 0 : 5000
}

# Touched by the s09 PR to trigger this workspace for the "…and N more workspaces" check.

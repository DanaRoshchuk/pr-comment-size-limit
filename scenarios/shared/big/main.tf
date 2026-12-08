# A plan just over the GitHub limit (262,144 bytes) whose addresses alone still fit, so Scalr
# renders it in full, finds it too big and renders it again with 5 rows per list.
# Shared by s01, s02, s04 and s09. Apply it once from main before any of those PRs.
#
# Stages, set in the PR:
#   "base"        main: 2,000 + 1,000 resources to apply.
#   "pr"          s01, s04, s09: 500 to create, 2,000 to update, 500 to delete.
#   "destructive" s02: 500 to create, 1,960 to update, 40 to replace, 40 to delete.
terraform {
  required_version = ">= 1.5.0"
}

locals {
  stage = "destructive"

  kept_count    = { base = 2000, pr = 2500, destructive = 2500 }[local.stage]
  deleted_count = { base = 1000, pr = 500, destructive = 960 }[local.stage]
  replaced      = local.stage == "destructive" ? 40 : 0
  updated_below = local.stage == "base" ? 0 : 2000
}

# Long resource names make each diff line about 110-150 characters.
resource "terraform_data" "pr_comment_size_limit_resource_with_a_deliberately_long_name" {
  count            = local.kept_count
  input            = count.index >= local.replaced && count.index < local.updated_below ? "v2" : "v1"
  triggers_replace = count.index < local.replaced ? "v2" : "v1"
}

resource "terraform_data" "pr_comment_size_limit_deleted_resource_with_a_very_long_name" {
  count = local.deleted_count
}

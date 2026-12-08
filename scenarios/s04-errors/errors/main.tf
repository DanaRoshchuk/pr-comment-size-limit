# Plan fails with 20 errors in the PR, so the error list gets cut to 5 lines once the comment
# is over the limit. The PR also flips scenarios/shared/big to push the comment over it.
terraform {
  required_version = ">= 1.5.0"
}

locals {
  stage = "base"
}

resource "terraform_data" "planned_failure" {
  count = 20

  lifecycle {
    precondition {
      condition     = local.stage == "base"
      error_message = "S41352 planned failure ${count.index}"
    }
  }
}

# Touched by the s09 PR to trigger this workspace for the "…and N more workspaces" check.

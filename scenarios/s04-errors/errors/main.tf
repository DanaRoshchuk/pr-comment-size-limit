# Plan fails with 20 errors in the PR, so the error list gets cut to 5 lines once the comment
# is over the limit. The PR also flips scenarios/shared/big to push the comment over it.
# Scalr keeps only distinct error summaries. Failed preconditions all share the summary
# "Resource precondition failed" and collapse into one line, so each error here is a missing
# scalr_role, whose summary includes the role name. Scalr passes SCALR_TOKEN and
# SCALR_HOSTNAME to the run.
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    scalr = {
      source = "registry.scalr.io/scalr/scalr"
    }
  }
}

locals {
  stage = "base"
}

data "scalr_role" "missing" {
  count = local.stage == "base" ? 0 : 20
  name  = "s41352-missing-role-${count.index}"
}

# Touched by the s09 PR to trigger this workspace for the "…and N more workspaces" check.

# Errored dry run for the AI error explanation checks. The PR fails the plan with 3 errors.
# Each error is a missing scalr_role, so each keeps its own summary, as in s04. The model
# doesn't write the test texts on demand, so the AI error explanation is stored on the
# testenv by a script before `/scalr ai-explain` re-renders the comment.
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
  count = local.stage == "base" ? 0 : 3
  name  = "s41352-ai-error-role-${count.index}"
}

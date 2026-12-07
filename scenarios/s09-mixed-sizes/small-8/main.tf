# 8 creates in the PR. Next to the over-limit shared/big plan it is cut to 5 rows plus
# "… 3 more to create" with its own "Open the run" link.
terraform {
  required_version = ">= 1.5.0"
}

locals {
  stage = "base"

  creates = 8
}

resource "terraform_data" "small" {
  count = local.stage == "base" ? 0 : local.creates
  input = count.index
}

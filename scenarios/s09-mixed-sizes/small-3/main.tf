# 3 creates in the PR. Next to the over-limit shared/big plan it keeps all 3 rows and gets no
# "Open the run for the full plan" link.
terraform {
  required_version = ">= 1.5.0"
}

locals {
  stage = "base"

  creates = 3
}

resource "terraform_data" "small" {
  count = local.stage == "base" ? 0 : local.creates
  input = count.index
}

# One more workspace for the s09 PR. Its commit also touches the folders of the other GitHub
# workspaces, so it triggers 11 runs. The report lists the comment runs quota (10 by default)
# and ends with "…and 1 more workspace".
terraform {
  required_version = ">= 1.5.0"
}

resource "terraform_data" "extra" {}

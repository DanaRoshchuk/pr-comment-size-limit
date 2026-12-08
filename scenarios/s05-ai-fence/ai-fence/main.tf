# A small plan for the AI summary bug. Its dry run gets an AI summary that ends inside a code
# block nested in a list item. Scalr closes the block with a fence at column 0, which ends the
# list item and opens a new code block that swallows the rest of the comment.
# The model doesn't end its text like this on demand, so the summary is stored on the testenv
# by a script before `/scalr ai-explain` re-renders the comment. Retested on PR 13925 head 10dbee7; long summary for the details_omitted log.
terraform {
  required_version = ">= 1.4.0"
}

locals {
  stage = "pr"
}

resource "terraform_data" "bucket" {
  count = local.stage == "base" ? 0 : 3
}

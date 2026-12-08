# Tag names come from a sensitive variable. The comment must show "(sensitive value)" for the
# name and "(known after apply)" for a new tag's id, never the variable's value.
# Apply once from main (1 tag), then the PR renames it (update) and adds a second one (create).
# Needs the Terraform variable account_id on the workspace. Scalr passes SCALR_TOKEN and
# SCALR_HOSTNAME to the run.
terraform {
  required_version = ">= 1.5.0"
  required_providers {
    scalr = {
      source = "registry.scalr.io/scalr/scalr"
    }
  }
}

variable "account_id" {
  type        = string
  description = "Account the tags are created in, acc-..."
}

variable "tag_prefix" {
  type      = string
  sensitive = true
  default   = "qa-41352-secret"
}

locals {
  stage = "base"
}

resource "scalr_tag" "sensitive" {
  count      = local.stage == "base" ? 1 : 2
  name       = "${var.tag_prefix}-${count.index}-${local.stage}"
  account_id = var.account_id
}

# Touched by the s09 PR to trigger this workspace for the "…and N more workspaces" check.

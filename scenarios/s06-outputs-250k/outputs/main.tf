# 5 outputs, each a list of 60 strings of 1,000 characters. Scalr shows up to 50 lines of
# an output, so each output adds about 49,000 characters and the report is about 250,000 characters.
# GitHub and GitHub Enterprise: fits (under 262,144 bytes). Azure DevOps: over 150,000, lists empty.
terraform {
  required_version = ">= 1.5.0"
}

locals {
  stage = "base"
  value = local.stage == "base" ? ["base"] : [for i in range(60) : format("%01000d", i)]
}

output "big_01" {
  value = local.value
}

output "big_02" {
  value = local.value
}

output "big_03" {
  value = local.value
}

output "big_04" {
  value = local.value
}

output "big_05" {
  value = local.value
}

# Touched by the s09 PR to trigger this workspace for the "…and N more workspaces" check.

# 10 outputs, each a list of 60 strings of 1,000 characters. Scalr shows up to 50 lines of
# an output, so each output adds about 49,000 characters and the report is about 500,000 characters.
# GitLab: fits (under 1,000,000). On master anything over 150,000 characters lost its details.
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

output "big_06" {
  value = local.value
}

output "big_07" {
  value = local.value
}

output "big_08" {
  value = local.value
}

output "big_09" {
  value = local.value
}

output "big_10" {
  value = local.value
}

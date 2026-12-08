# 3,000 creates with Cyrillic keys: the diff is under 262,144 characters but over 262,144
# UTF-8 bytes. GitHub counts bytes, so the comment must be cut, not rejected.
# range() stops at 1,024 elements, so the keys come from nested ranges.
terraform {
  required_version = ">= 1.5.0"
}

locals {
  stage = "base"
  keys = toset(flatten([
    for a in range(3) : [for b in range(1000) : format("сервер-продакшн-кластер-%d%03d", a, b)]
  ]))
}

resource "terraform_data" "keys" {
  for_each = local.stage == "base" ? toset([]) : local.keys
}

# Touched by the s09 PR to trigger this workspace for the "…and N more workspaces" check.

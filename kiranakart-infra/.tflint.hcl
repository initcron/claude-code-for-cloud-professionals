# .tflint.hcl: written for the companion repo (chapter 7 names it, does not print it).
# The AWS ruleset is a plugin download: run `tflint --init` only after a yes.
config {
  call_module_type = "local"
}

plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "aws" {
  enabled = true
  version = "0.38.0" # pin the current release; not checked offline
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

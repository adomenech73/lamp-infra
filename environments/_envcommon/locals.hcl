# locals.hcl - Common local variables
locals {
  env_vars = yamldecode(file("${get_terragrunt_dir()}/env_vars.yaml"))

  # Common naming convention
  name_prefix = "${local.env_name}-lamp"

  # Default availability zones
  default_availability_zones = {
    "us-east-1" = ["us-east-1a", "us-east-1b", "us-east-1c"]
    "us-west-2" = ["us-west-2a", "us-west-2b", "us-west-2c"]
  }
}

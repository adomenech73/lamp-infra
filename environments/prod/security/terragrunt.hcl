# security/terragrunt.hcl - Security layer
include "envcommon" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/envcommon.hcl"
}

include "locals" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/locals.hcl"
}

dependency "networking" {
  config_path = "../networking"

  mock_outputs = {
    vpc_id = "vpc-mock123456"
  }
}

terraform {
  source = "../../../modules//security"
}

inputs = merge(
  include.envcommon.inputs,
  include.locals.locals.env_vars.security,
  {
    # Security specific inputs
    vpc_id = dependency.networking.outputs.vpc_id
    allowed_ssh_cidr_blocks = include.locals.locals.env_vars.security.allowed_ssh_cidr_blocks
    enable_key_rotation = include.locals.locals.env_vars.security.enable_key_rotation
    enable_https = include.locals.locals.env_vars.compute.enable_https
  }
)

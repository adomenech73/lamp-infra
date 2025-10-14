# environments/test/security/terragrunt.hcl - Test security
include "envcommon" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/envcommon.hcl"
}

include "locals" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/locals.hcl"
}

dependency "networking" {
  config_path = "../networking"

  mock_outputs = {
    vpc_id = "vpc-testmock123"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

terraform {
  source = "../../../modules//security"
}

inputs = merge(
  include.envcommon.inputs,
  {
    # Test security configuration
    vpc_id = dependency.networking.outputs.vpc_id
    allowed_ssh_cidr_blocks = ["10.2.0.0/16"]  # VPC-only access for test
    enable_key_rotation = true
    enable_https = false  # No HTTPS in test for simplicity
  }
)

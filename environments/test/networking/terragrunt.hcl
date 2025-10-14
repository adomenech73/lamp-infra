# environments/test/networking/terragrunt.hcl - Test networking
include "envcommon" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/envcommon.hcl"
}

include "locals" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/locals.hcl"
}

terraform {
  source = "../../../modules//networking"
}

inputs = merge(
  include.envcommon.inputs,
  {
    # Test networking configuration
    vpc_cidr           = "10.2.0.0/16"
    availability_zones = ["us-west-2a", "us-west-2b"]
    enable_nat_gateway = true
    single_nat_gateway = true  # Cost optimization for test
    enable_vpn_endpoint = false
  }
)

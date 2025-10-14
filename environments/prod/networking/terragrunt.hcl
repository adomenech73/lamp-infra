# networking/terragrunt.hcl - Networking layer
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
  include.locals.locals.env_vars.networking,
  {
    # Networking specific inputs
    vpc_cidr = include.locals.locals.env_vars.networking.vpc_cidr
    availability_zones = include.locals.locals.env_vars.networking.availability_zones
    enable_nat_gateway = include.locals.locals.env_vars.networking.enable_nat_gateway
    single_nat_gateway = include.locals.locals.env_vars.networking.single_nat_gateway
    enable_vpn_endpoint = include.locals.locals.env_vars.networking.enable_vpn_endpoint
  }
)

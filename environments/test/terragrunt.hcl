# test/terragrunt.hcl - Test environment configuration
include "envcommon" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/envcommon.hcl"
}

include "locals" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/locals.hcl"
}

inputs = merge(
  include.envcommon.inputs,
  {
    # Test-specific overrides
    environment = "test"
    aws_region  = "us-west-2"

    # Test-specific tags
    common_tags = merge(
      include.envcommon.inputs.common_tags,
      {
        CostCenter   = "LAMP-Testing"
        DataClass    = "Internal"
        Environment  = "Testing"
        BusinessUnit = "Development"
      }
    )
  }
)

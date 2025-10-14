# prod/terragrunt.hcl - Production environment configuration
include "envcommon" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/envcommon.hcl"
}

include "locals" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/locals.hcl"
}

inputs = merge(
  include.envcommon.inputs,
  {
    # Production-specific overrides
    environment = "prod"
    aws_region  = "us-east-1"

    # Production-specific tags
    common_tags = merge(
      include.envcommon.inputs.common_tags,
      {
        CostCenter   = "LAMP-Production"
        DataClass    = "Confidential"
        Compliance   = "PCI-DSS"
        BusinessUnit = "E-Commerce"
      }
    )
  }
)

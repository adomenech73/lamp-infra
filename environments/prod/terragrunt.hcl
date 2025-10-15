# environments/prod/terragrunt.hcl - Production environment configuration
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_name = "prod"
  env_vars = yamldecode(file("${get_terragrunt_dir()}/env_vars.yaml"))

  # Handle case where root inputs might not be available yet
  root_inputs = try(include.root.inputs, {
    aws_region = "us-east-1"
    use_localstack = false
    account_id = "123456789012"
    common_tags = {}
  })

  common_tags = merge(
    local.root_inputs.common_tags,
    {
      Environment   = local.env_name
      CostCenter    = "LAMP-Production"
      DataClass     = "Confidential"
      Compliance    = "PCI-DSS"
      BusinessUnit  = "E-Commerce"
    }
  )
}

inputs = merge(
  local.root_inputs,
  local.env_vars,
  {
    environment = local.env_name
    common_tags = local.common_tags
    aws_region  = "us-east-1"
  }
)

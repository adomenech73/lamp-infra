# environments/local/terragrunt.hcl - LocalStack environment configuration
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_name = "local"
  env_vars = yamldecode(file("${get_terragrunt_dir()}/env_vars.yaml"))

  root_inputs = try(include.root.inputs, {
    aws_region = "us-east-1"
    use_localstack = true  # Always true for local environment
    account_id = "000000000000"  # LocalStack default
    common_tags = {}
  })

  common_tags = merge(
    local.root_inputs.common_tags,
    {
      Environment  = local.env_name
      CostCenter   = "LAMP-Local"
      DataClass    = "Test"
      BusinessUnit = "Development"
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
    use_localstack = true  # Force LocalStack for this environment
  }
)

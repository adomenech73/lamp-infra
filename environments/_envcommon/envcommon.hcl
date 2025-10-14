# environments/_envcommon/envcommon.hcl - Enhanced common configuration
locals {
  env_name = basename(get_terragrunt_dir())

  # Determine if this is a production environment
  is_production = local.env_name == "prod"

  # Environment-specific settings
  env_settings = {
    prod = {
      deletion_protection     = true
      skip_final_snapshot     = false
      enable_continuous_backup = true
      multi_az                = true
      min_instances           = 2
    }
    test = {
      deletion_protection     = false
      skip_final_snapshot     = true
      enable_continuous_backup = false
      multi_az                = false
      min_instances           = 1
    }
  }

  current_env_settings = local.env_settings[local.env_name]
}

# Include root configuration
include "root" {
  path = find_in_parent_folders()
}

# Common environment inputs
inputs = {
  environment = local.env_name
  common_tags = {
    Environment = local.env_name
    Project     = "lamp-stack"
    ManagedBy   = "terragrunt"
    Repository  = "github.com/your-org/lamp-infrastructure"
  }
}

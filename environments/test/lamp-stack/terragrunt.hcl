# environments/test/lamp-stack/terragrunt.hcl
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_name = "test"
  env_vars = yamldecode(file("${get_terragrunt_dir()}/../env_vars.yaml"))

  # Handle case where root inputs might not be available yet
  root_inputs = try(include.root.inputs, {
    aws_region = "us-west-2"
    use_localstack = false
    account_id = "123456789012"
    common_tags = {}
  })

  common_tags = merge(
    local.root_inputs.common_tags,
    {
      Environment = local.env_name
      Project     = "lamp-stack"
    }
  )
}

terraform {
  source = "${get_terragrunt_dir()}/../../../modules//lamp-stack"
}

dependency "networking" {
  config_path = "${get_terragrunt_dir()}/../networking"

  mock_outputs = {
    vpc_id             = "vpc-testmock123"
    private_subnet_ids = ["subnet-test1", "subnet-test2"]
    public_subnet_ids  = ["subnet-test3", "subnet-test4"]
    availability_zones = ["us-west-2a", "us-west-2b"]
    vpc_cidr_block     = "10.2.0.0/16"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "security" {
  config_path = "${get_terragrunt_dir()}/../security"

  mock_outputs = {
    kms_key_id            = "arn:aws:kms:us-west-2:123456789012:key/test-mock-key"
    kms_key_arn           = "arn:aws:kms:us-west-2:123456789012:key/test-mock-key"
    alb_security_group_id = "sg-testmock123"
    web_security_group_id = "sg-testmock456"
    db_security_group_id  = "sg-testmock789"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = merge(
  local.root_inputs,
  local.env_vars,
  {
    environment = local.env_name
    common_tags = local.common_tags

    # Test-specific LAMP stack configuration
    db_name                 = "lamp_test"
    db_username             = "lamp_test"
    db_instance_class       = "db.t3.medium"
    multi_az                = false
    backup_retention_period = 7
    deletion_protection     = false
    skip_final_snapshot     = true

    instance_count    = 2
    instance_type     = "t3.medium"
    key_name          = get_env("TF_VAR_key_name", "test-lamp-key")
    php_version       = "8.1"
    enable_https      = false
    certificate_arn   = ""

    min_size         = 1
    max_size         = 3
    desired_capacity = 2

    enable_s3_versioning = true

    backup_retention_days    = 7
    enable_continuous_backup = false
    backup_schedule          = "cron(0 3 * * ? *)"
    cold_storage_after_days  = 30
    delete_after_days        = 30

    use_localstack = get_env("TF_VAR_use_localstack", "false") == "true"
    db_password    = get_env("TF_VAR_db_password", "mock-test-password-123")

    # Networking from dependencies
    vpc_id             = dependency.networking.outputs.vpc_id
    private_subnet_ids = dependency.networking.outputs.private_subnet_ids
    public_subnet_ids  = dependency.networking.outputs.public_subnet_ids
    availability_zones = dependency.networking.outputs.availability_zones

    # Security from dependencies
    kms_key_id            = dependency.security.outputs.kms_key_id
    alb_security_group_id = dependency.security.outputs.alb_security_group_id
    web_security_group_id = dependency.security.outputs.web_security_group_id
    db_security_group_id  = dependency.security.outputs.db_security_group_id
  }
)

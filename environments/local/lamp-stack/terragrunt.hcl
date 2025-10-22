# environments/local/lamp-stack/terragrunt.hcl - LocalStack LAMP stack
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_name = "local"
  env_vars = yamldecode(file("${get_terragrunt_dir()}/../env_vars.yaml"))

  root_inputs = try(include.root.inputs, {
    aws_region = "us-east-1"
    use_localstack = true
    account_id = "000000000000"
    common_tags = {}
  })

  common_tags = merge(
    local.root_inputs.common_tags,
    {
      Environment = local.env_name
      Project     = "lamp-stack-local"
    }
  )
}

terraform {
  source = "${get_terragrunt_dir()}/../../../modules//lamp-stack"
}

dependency "networking" {
  config_path = "${get_terragrunt_dir()}/../networking"

  mock_outputs = {
    vpc_id             = "vpc-localmock123"
    private_subnet_ids = ["subnet-local1", "subnet-local2"]
    public_subnet_ids  = ["subnet-local3", "subnet-local4"]
    availability_zones = ["us-east-1a", "us-east-1b"]
    vpc_cidr_block     = "10.3.0.0/16"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "security" {
  config_path = "${get_terragrunt_dir()}/../security"

  mock_outputs = {
    kms_key_id            = "arn:aws:kms:us-east-1:000000000000:key/local-mock-key"
    kms_key_arn           = "arn:aws:kms:us-east-1:000000000000:key/local-mock-key"
    alb_security_group_id = "sg-localmock123"
    web_security_group_id = "sg-localmock456"
    db_security_group_id  = "sg-localmock789"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = merge(
  local.root_inputs,
  local.env_vars,
  {
    environment = local.env_name
    common_tags = local.common_tags
    aws_region  = "us-east-1"
    use_localstack = true

    # LocalStack-specific LAMP stack configuration
    db_name                 = "lamp_local"
    db_username             = "lamp_local"
    db_instance_class       = "db.t3.micro"
    multi_az                = false
    backup_retention_period = 1
    deletion_protection     = false
    skip_final_snapshot     = true

    instance_count    = 1
    instance_type     = "t3.micro"
    key_name          = "local-lamp-key"
    php_version       = "8.1"
    enable_https      = false
    certificate_arn   = ""

    min_size         = 1
    max_size         = 1
    desired_capacity = 1

    enable_s3_versioning = false  # Disable for local testing

    // backup_retention_days    = 1
    // enable_continuous_backup = false
    // backup_schedule          = "cron(0 2 * * ? *)"
    // cold_storage_after_days  = 7
    // delete_after_days        = 7

    db_password = "local-test-password-123"  # Hardcoded for local testing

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

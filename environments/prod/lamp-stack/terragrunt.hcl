# environments/prod/lamp-stack/terragrunt.hcl - Production LAMP stack
include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_name = "prod"
  env_vars = yamldecode(file("${get_terragrunt_dir()}/../env_vars.yaml"))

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

terraform {
  source = "${get_terragrunt_dir()}/../../../modules//lamp-stack"
}

dependency "networking" {
  config_path = "${get_terragrunt_dir()}/../networking"

  mock_outputs = {
    vpc_id             = "vpc-prodmock123"
    private_subnet_ids = ["subnet-prod1", "subnet-prod2", "subnet-prod3"]
    public_subnet_ids  = ["subnet-prod4", "subnet-prod5", "subnet-prod6"]
    availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
    vpc_cidr_block     = "10.1.0.0/16"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "security" {
  config_path = "${get_terragrunt_dir()}/../security"

  mock_outputs = {
    kms_key_id            = "arn:aws:kms:us-east-1:123456789012:key/prod-mock-key"
    kms_key_arn           = "arn:aws:kms:us-east-1:123456789012:key/prod-mock-key"
    alb_security_group_id = "sg-prodmock123"
    web_security_group_id = "sg-prodmock456"
    db_security_group_id  = "sg-prodmock789"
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

    # Production-specific LAMP stack configuration
    db_name                 = local.env_vars.database.db_name
    db_username             = "lamp_prod"
    db_instance_class       = local.env_vars.database.db_instance_class
    multi_az                = local.env_vars.database.multi_az
    backup_retention_period = local.env_vars.database.backup_retention_period
    deletion_protection     = local.env_vars.database.deletion_protection
    skip_final_snapshot     = false

    instance_count    = local.env_vars.compute.instance_count
    instance_type     = local.env_vars.compute.instance_type
    key_name          = get_env("TF_VAR_key_name", "prod-lamp-key")
    php_version       = "8.1"
    enable_https      = local.env_vars.compute.enable_https
    certificate_arn   = get_env("TF_VAR_certificate_arn", "")

    min_size         = local.env_vars.compute.min_size
    max_size         = local.env_vars.compute.max_size
    desired_capacity = local.env_vars.compute.desired_capacity

    enable_s3_versioning = true

    backup_retention_days    = local.env_vars.backup.backup_retention_days
    enable_continuous_backup = local.env_vars.backup.enable_continuous_backup
    backup_schedule          = "cron(0 2 * * ? *)"  # 2 AM daily
    cold_storage_after_days  = local.env_vars.backup.cold_storage_after_days
    delete_after_days        = local.env_vars.backup.delete_after_days

    use_localstack = get_env("TF_VAR_use_localstack", "false") == "true"
    db_password    = get_env("TF_VAR_db_password", "")

    # Networking configuration
    vpc_cidr           = local.env_vars.networking.vpc_cidr
    availability_zones = local.env_vars.networking.availability_zones
    enable_nat_gateway = local.env_vars.networking.enable_nat_gateway
    single_nat_gateway = local.env_vars.networking.single_nat_gateway
    enable_vpn_endpoint = local.env_vars.networking.enable_vpn_endpoint

    # Security configuration
    allowed_ssh_cidr_blocks = local.env_vars.security.allowed_ssh_cidr_blocks
    enable_key_rotation     = local.env_vars.security.enable_key_rotation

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

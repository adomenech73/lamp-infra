# lamp-stack/terragrunt.hcl - Main LAMP stack
include "envcommon" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/envcommon.hcl"
}

include "locals" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/locals.hcl"
}

include "lamp_stack_common" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/lamp-stack.hcl"
}

terraform {
  source = "../../../modules//lamp-stack"
}

# Add these to the inputs section
inputs = merge(
  include.envcommon.inputs,
  include.lamp_stack_common.inputs,
  include.locals.locals.env_vars.database,
  include.locals.locals.env_vars.compute,
  include.locals.locals.env_vars.backup,
  include.locals.locals.env_vars.networking,
  include.locals.locals.env_vars.security,
  {
    # Networking configuration
    vpc_cidr           = include.locals.locals.env_vars.networking.vpc_cidr
    availability_zones = include.locals.locals.env_vars.networking.availability_zones
    enable_nat_gateway = include.locals.locals.env_vars.networking.enable_nat_gateway
    single_nat_gateway = include.locals.locals.env_vars.networking.single_nat_gateway
    enable_vpn_endpoint = include.locals.locals.env_vars.networking.enable_vpn_endpoint

    # Security configuration
    allowed_ssh_cidr_blocks = include.locals.locals.env_vars.security.allowed_ssh_cidr_blocks
    enable_key_rotation     = include.locals.locals.env_vars.security.enable_key_rotation
    enable_https            = include.locals.locals.env_vars.security.enable_https

    # Database configuration
    db_name                 = include.locals.locals.env_vars.database.db_name
    db_instance_class       = include.locals.locals.env_vars.database.db_instance_class
    multi_az                = include.locals.locals.env_vars.database.multi_az
    backup_retention_period = include.locals.locals.env_vars.database.backup_retention_period
    deletion_protection     = include.locals.locals.env_vars.database.deletion_protection
    skip_final_snapshot     = include.locals.locals.env_vars.database.skip_final_snapshot

    # Compute configuration
    instance_count    = include.locals.locals.env_vars.compute.instance_count
    instance_type     = include.locals.locals.env_vars.compute.instance_type
    min_size          = include.locals.locals.env_vars.compute.min_size
    max_size          = include.locals.locals.env_vars.compute.max_size
    desired_capacity  = include.locals.locals.env_vars.compute.desired_capacity
    enable_https      = include.locals.locals.env_vars.compute.enable_https

    # Backup configuration
    backup_retention_days    = include.locals.locals.env_vars.backup.backup_retention_days
    enable_continuous_backup = include.locals.locals.env_vars.backup.enable_continuous_backup
    cold_storage_after_days  = include.locals.locals.env_vars.backup.cold_storage_after_days
    delete_after_days        = include.locals.locals.env_vars.backup.delete_after_days

    # Storage configuration
    enable_s3_versioning = include.locals.locals.env_vars.storage.enable_s3_versioning

    # Sensitive variables
    db_password = get_env("TF_VAR_db_password", "")
    certificate_arn = get_env("TF_VAR_certificate_arn", "")
    key_name = get_env("TF_VAR_key_name", "")
  }
)

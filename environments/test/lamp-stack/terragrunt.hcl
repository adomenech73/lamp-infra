# environments/test/lamp-stack/terragrunt.hcl - Test LAMP stack
include "envcommon" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/envcommon.hcl"
}

include "locals" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/locals.hcl"
}

include "lamp_stack_common" {
  path = "${get_parent_terragrunt_dir()}/_envcommon/lamp-stack.hcl"
}

dependency "networking" {
  config_path = "../networking"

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
  config_path = "../security"

  mock_outputs = {
    kms_key_id           = "arn:aws:kms:us-west-2:123456789012:key/test-mock-key"
    kms_key_arn          = "arn:aws:kms:us-west-2:123456789012:key/test-mock-key"
    alb_security_group_id = "sg-testmock123"
    web_security_group_id = "sg-testmock456"
    db_security_group_id  = "sg-testmock789"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

terraform {
  source = "../../../modules//lamp-stack"
}

inputs = merge(
  include.envcommon.inputs,
  include.lamp_stack_common.inputs,
  {
    # Test-specific LAMP stack configuration

    # Database configuration
    db_name                 = "lamp_test"
    db_username             = "lamp_test"
    db_instance_class       = "db.t3.medium"
    multi_az                = false  # Single AZ for cost savings
    backup_retention_period = 7
    deletion_protection     = false  # Allow easy cleanup
    skip_final_snapshot     = true   # Skip snapshot for test

    # Compute configuration
    instance_count    = 2
    instance_type     = "t3.medium"
    key_name          = get_env("TF_VAR_key_name", "test-lamp-key")
    php_version       = "8.1"
    enable_https      = false  # No HTTPS in test
    certificate_arn   = ""

    # Auto Scaling configuration
    min_size         = 1
    max_size         = 3
    desired_capacity = 2

    # Storage configuration
    enable_s3_versioning = true

    # Backup configuration
    backup_retention_days    = 7
    enable_continuous_backup = false
    backup_schedule          = "cron(0 3 * * ? *)"  # 3 AM daily
    cold_storage_after_days  = 30
    delete_after_days        = 30

    # Development configuration
    use_localstack = get_env("TF_VAR_use_localstack", "false") == "true"

    # Sensitive variables (use environment variables or mock values for test)
    db_password = get_env("TF_VAR_db_password", "mock-test-password-123")

    # Networking from dependencies
    vpc_id             = dependency.networking.outputs.vpc_id
    private_subnet_ids = dependency.networking.outputs.private_subnet_ids
    public_subnet_ids  = dependency.networking.outputs.public_subnet_ids
    availability_zones = dependency.networking.outputs.availability_zones

    # Security from dependencies
    kms_key_id           = dependency.security.outputs.kms_key_id
    alb_security_group_id = dependency.security.outputs.alb_security_group_id
    web_security_group_id = dependency.security.outputs.web_security_group_id
    db_security_group_id  = dependency.security.outputs.db_security_group_id
  }
)

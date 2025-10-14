# environments/_envcommon/lamp-stack.hcl - Common inputs for LAMP stack
dependency "networking" {
  config_path = "../networking"

  mock_outputs = {
    vpc_id             = "vpc-mock123456"
    private_subnet_ids = ["subnet-mock1", "subnet-mock2"]
    public_subnet_ids  = ["subnet-mock3", "subnet-mock4"]
    availability_zones = ["us-east-1a", "us-east-1b"]
    vpc_cidr_block     = "10.0.0.0/16"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

dependency "security" {
  config_path = "../security"

  mock_outputs = {
    kms_key_id           = "arn:aws:kms:us-east-1:123456789012:key/mock-key"
    kms_key_arn          = "arn:aws:kms:us-east-1:123456789012:key/mock-key"
    alb_security_group_id = "sg-mock123456"
    web_security_group_id = "sg-mock234567"
    db_security_group_id  = "sg-mock345678"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "init"]
}

inputs = {
  # Networking dependencies
  vpc_id              = dependency.networking.outputs.vpc_id
  private_subnet_ids  = dependency.networking.outputs.private_subnet_ids
  public_subnet_ids   = dependency.networking.outputs.public_subnet_ids
  availability_zones  = dependency.networking.outputs.availability_zones

  # Security dependencies
  kms_key_id           = dependency.security.outputs.kms_key_id
  alb_security_group_id = dependency.security.outputs.alb_security_group_id
  web_security_group_id = dependency.security.outputs.web_security_group_id
  db_security_group_id  = dependency.security.outputs.db_security_group_id
}

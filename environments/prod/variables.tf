# ============ Sensitive Variables (should come from secrets) ============
variable "db_password" {
  description = "Database master password - should come from AWS Secrets Manager or similar"
  type        = string
  sensitive   = true
  default     = "" # Empty means generate random password
}

# ============ Certificate Configuration ============
variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS - should be provisioned separately"
  type        = string
  default     = ""
}

# ============ VPN Configuration ============
variable "vpn_cidr" {
  description = "CIDR block for VPN access - should match your corporate VPN"
  type        = string
  default     = "192.168.1.0/24"
}

# ============ SSH Key Configuration ============
variable "key_name" {
  description = "SSH key pair name for EC2 instances - must exist in AWS"
  type        = string
  default     = ""
}

# ============ Optional: Additional Environment Variables ============
variable "backup_vault_lock" {
  description = "Enable backup vault lock for compliance (irreversible)"
  type        = bool
  default     = false
}

variable "enable_enhanced_monitoring" {
  description = "Enable enhanced monitoring for RDS"
  type        = bool
  default     = true
}

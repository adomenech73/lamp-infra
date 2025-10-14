# ============ Sensitive Variables ============
variable "db_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
  default     = "" # Empty means generate random password
}

# ============ Certificate Configuration ============
variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
  default     = ""
}

# ============ VPN Configuration ============
variable "vpn_cidr" {
  description = "CIDR block for VPN access"
  type        = string
  default     = "10.0.0.0/16"
}

# ============ SSH Key Configuration ============
variable "key_name" {
  description = "SSH key pair name for EC2 instances"
  type        = string
  default     = ""
}

# ============ Optional: Test-Specific Variables ============
variable "enable_detailed_monitoring" {
  description = "Enable detailed CloudWatch monitoring for test instances"
  type        = bool
  default     = false
}

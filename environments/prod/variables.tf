variable "db_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
  default     = "" # Empty means generate random password
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS"
  type        = string
  default     = ""
}

variable "vpn_cidr" {
  description = "CIDR block for VPN access"
  type        = string
  default     = "192.168.1.0/24"
}

variable "key_name" {
  description = "SSH key pair name for EC2 instances"
  type        = string
  default     = ""
}

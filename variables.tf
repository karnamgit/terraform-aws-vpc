variable "name" {
  description = "Name prefix applied to the VPC and its resources."
  type        = string

  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "name must not be empty."
  }
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "public_subnet_cidrs" {
  description = "Map of availability zone names to public subnet IPv4 CIDR blocks. An empty map creates no public subnets."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for cidr in values(var.public_subnet_cidrs) : can(cidrhost(cidr, 0))])
    error_message = "Every public subnet value must be a valid IPv4 CIDR block."
  }
}

variable "private_subnet_cidrs" {
  description = "Map of availability zone names to private subnet IPv4 CIDR blocks. An empty map creates no private subnets."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for cidr in values(var.private_subnet_cidrs) : can(cidrhost(cidr, 0))])
    error_message = "Every private subnet value must be a valid IPv4 CIDR block."
  }
}

variable "enable_nat_gateway" {
  description = "Create NAT gateway resources and default routes for private subnets. NAT gateways incur AWS charges."
  type        = bool
  default     = false
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway for all private subnets instead of one per public subnet availability zone."
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Enable DNS resolution in the VPC."
  type        = bool
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to all supported resources. Resource-specific Name tags are added by the module."
  type        = map(string)
  default     = {}
}
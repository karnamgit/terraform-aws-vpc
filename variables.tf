variable "name" {
  description = "Name prefix applied to all resources."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "subnet_cidr" {
  description = "IPv4 CIDR block for the subnet."
  type        = string
}

variable "availability_zone" {
  description = "Availability zone for the subnet."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for the VM."
  type        = string
  default     = "t3.micro"
}

variable "tags" {
  description = "Tags applied to all supported resources."
  type        = map(string)
  default     = {}
}

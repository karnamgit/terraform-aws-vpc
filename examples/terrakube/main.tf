provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source = "../.."

  name     = "terrakube-sandbox"
  vpc_cidr = "10.42.0.0/16"

  public_subnet_cidrs = {
    "us-east-1a" = "10.42.1.0/24"
    "us-east-1b" = "10.42.2.0/24"
  }

  private_subnet_cidrs = {
    "us-east-1a" = "10.42.11.0/24"
    "us-east-1b" = "10.42.12.0/24"
  }

  enable_nat_gateway = false

  tags = {
    Environment = "sandbox"
    ManagedBy   = "Terrakube"
  }
}
provider "aws" {
  region = var.aws_region
}

module "vpc" {
  source = "../.."

  name              = "terrakube-sandbox"
  vpc_cidr          = "10.42.0.0/16"
  subnet_cidr       = "10.42.1.0/24"
  availability_zone = "${var.aws_region}a"

  tags = {
    Environment = "sandbox"
    ManagedBy   = "Terrakube"
  }
}

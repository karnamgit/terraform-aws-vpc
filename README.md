# Terraform AWS VPC module

Creates an IPv4 VPC with optional public and private subnets, route tables, an internet gateway, and optional NAT gateways. AWS provider configuration and credentials are supplied by the calling root module.

## Terrakube example

This repository includes a ready-to-plan root module in `examples/terrakube`. In Terrakube, configure a workspace with this Git repository as its source and set **Working directory** to `examples/terrakube`. The example uses two public and two private subnets in `us-east-1`; change the region and availability-zone keys together when using another region.

Configure AWS credentials in the Terrakube execution environment, preferably through an IAM role. For local testing, the AWS provider can also read `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and optionally `AWS_SESSION_TOKEN` from the process environment. Never commit credentials or put them in Terraform variables or source files.

Run a plan first. The example leaves NAT gateways disabled to avoid hourly and data-processing charges. Private subnets therefore have no outbound internet route. Enable NAT only when private-subnet egress is needed; one NAT gateway is created when `single_nat_gateway` is true, or one per public-subnet AZ otherwise. A Plan does not create AWS resources; applying it does.

## GitHub Actions to Terrakube

`.github/workflows/terrakube.yml` runs formatting and validation on pushes to `main` and on manual dispatch. After validation, it queues a **Plan** in Terrakube; it never applies infrastructure.

The validation job uses a GitHub-hosted runner. The trigger job uses a repository-scoped GitHub Actions self-hosted runner on the Mac that can reach the local Minikube cluster. Keep `minikube tunnel` running while the trigger job runs. Restrict write access to this repository and protect `main`, because a self-hosted runner can access the local machine and Terrakube.

Create a Terrakube workspace for this repository in the target organization, with source branch `main` and working directory `examples/terrakube`. Configure AWS credentials securely in Terrakube itself. Add these repository Actions secrets:

| Secret | Value |
| --- | --- |
| `TERRAKUBE_API_URL` | `http://terrakube-api.localhost` for this local Minikube setup |
| `TERRAKUBE_API_TOKEN` | A Terrakube personal access token allowed to create runs in the workspace |
| `TERRAKUBE_ORGANIZATION_ID` | ID of the organization containing the workspace |
| `TERRAKUBE_WORKSPACE_ID` | ID of the VPC workspace |
| `TERRAKUBE_PLAN_TEMPLATE_ID` | ID of the Terrakube Plan template to use |

Also add the repository Actions variable `TERRAKUBE_TRIGGER_ENABLED` with value `true` after the self-hosted runner and secrets are configured. Until then, pushes still validate the module and example but skip the trigger job instead of leaving it queued for a missing runner. Once enabled, pushes to `main` call the Terrakube job API after validation. If the repository is later connected to a publicly reachable Terrakube deployment, update `TERRAKUBE_API_URL` accordingly; a GitHub-hosted runner cannot reach the local `.localhost` address.

## Use the published module

From a separate Terrakube workspace repository, call this module with a tagged Git reference:

```hcl
terraform {
  required_version = ">= 1.2.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0, < 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "git::https://github.com/karnamgit/terraform-aws-vpc.git?ref=v1.0.0"

  name     = "app-dev"
  vpc_cidr = "10.20.0.0/16"

  public_subnet_cidrs = {
    "us-east-1a" = "10.20.1.0/24"
    "us-east-1b" = "10.20.2.0/24"
  }

  private_subnet_cidrs = {
    "us-east-1a" = "10.20.11.0/24"
    "us-east-1b" = "10.20.12.0/24"
  }

  enable_nat_gateway = false

  tags = {
    Environment = "dev"
    ManagedBy   = "Terrakube"
  }
}
```

For Terraform runs, provide AWS credentials through Terrakube's secure environment/identity configuration. Do not store access keys in the repository. Use `enable_nat_gateway = true` when private subnets need outbound internet access; NAT gateways incur ongoing charges.

## Inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `string` | required | Name prefix for the VPC and resources. |
| `vpc_cidr` | `string` | required | VPC IPv4 CIDR block. |
| `public_subnet_cidrs` | `map(string)` | `{}` | Availability-zone-to-CIDR map for public subnets. |
| `private_subnet_cidrs` | `map(string)` | `{}` | Availability-zone-to-CIDR map for private subnets. |
| `enable_nat_gateway` | `bool` | `false` | Create NAT gateways and private default routes. |
| `single_nat_gateway` | `bool` | `true` | Share one NAT gateway, or create one per public subnet AZ. |
| `enable_dns_support` | `bool` | `true` | Enable VPC DNS resolution. |
| `enable_dns_hostnames` | `bool` | `true` | Enable VPC DNS hostnames. |
| `tags` | `map(string)` | `{}` | Tags added to supported resources. |

## Outputs

- `vpc_id`
- `vpc_cidr`
- `internet_gateway_id` (null when no public subnets are configured)
- `public_subnet_ids` (keyed by availability zone)
- `private_subnet_ids` (keyed by availability zone)
- `nat_gateway_ids`

## Validation

From this directory, run `terraform fmt -check -recursive`, `terraform init -backend=false`, and `terraform validate`. Validation does not create AWS resources and does not require AWS credentials.
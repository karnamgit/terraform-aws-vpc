# Terraform AWS VPC module

Creates a VPC with one public subnet, an internet gateway, and one EC2 VM (Amazon Linux 2023). The VM has no inbound access and requires IMDSv2. The AWS provider and credentials are supplied by the calling root module.

## Example

`examples/terrakube` is a ready-to-plan root module. In Terrakube, set the workspace **Working directory** to `examples/terrakube`.

```hcl
module "vpc" {
  source = "git::https://github.com/karnamgit/terraform-aws-vpc.git?ref=v1.0.0"

  name              = "app-dev"
  vpc_cidr          = "10.20.0.0/16"
  subnet_cidr       = "10.20.1.0/24"
  availability_zone = "us-east-1a"
}
```

## Inputs

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `string` | required | Name prefix for all resources. |
| `vpc_cidr` | `string` | required | VPC IPv4 CIDR block. |
| `subnet_cidr` | `string` | required | Subnet IPv4 CIDR block. |
| `availability_zone` | `string` | required | Availability zone for the subnet. |
| `instance_type` | `string` | `t3.micro` | EC2 instance type. |
| `tags` | `map(string)` | `{}` | Tags added to supported resources. |

## Outputs

- `vpc_id`
- `subnet_id`
- `instance_id`
- `instance_public_ip`

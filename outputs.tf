output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "subnet_id" {
  description = "ID of the subnet."
  value       = aws_subnet.this.id
}

output "instance_id" {
  description = "ID of the VM."
  value       = aws_instance.this.id
}

output "instance_public_ip" {
  description = "Public IP of the VM."
  value       = aws_instance.this.public_ip
}

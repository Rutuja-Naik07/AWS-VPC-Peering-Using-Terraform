# =============================================================================
#  outputs.tf  |  Useful values printed after `terraform apply`
# =============================================================================

output "vpc1_id" {
  description = "ID of VPC-1"
  value       = aws_vpc.vpc1.id
}

output "vpc2_id" {
  description = "ID of VPC-2"
  value       = aws_vpc.vpc2.id
}

output "subnet1_id" {
  description = "ID of Subnet-1"
  value       = aws_subnet.subnet1.id
}

output "subnet2_id" {
  description = "ID of Subnet-2"
  value       = aws_subnet.subnet2.id
}

output "internet_gateway_ids" {
  description = "IDs of the two Internet Gateways"
  value = {
    igw1 = aws_internet_gateway.igw1.id
    igw2 = aws_internet_gateway.igw2.id
  }
}

output "route_table_ids" {
  description = "IDs of the two route tables"
  value = {
    rt1 = aws_route_table.rt1.id
    rt2 = aws_route_table.rt2.id
  }
}

output "peering_connection_id" {
  description = "ID of the VPC peering connection"
  value       = aws_vpc_peering_connection.peer.id
}

output "peering_status" {
  description = "Peering status (expected: active)"
  value       = aws_vpc_peering_connection.peer.accept_status
}

output "ec2_private_ips" {
  description = "Private IPs of the test instances (empty unless create_test_instances = true)"
  value = var.create_test_instances ? {
    ec2_vpc1 = aws_instance.ec2_1[0].private_ip
    ec2_vpc2 = aws_instance.ec2_2[0].private_ip
  } : {}
}

output "test_instructions" {
  description = "How to verify connectivity"
  value = var.create_test_instances ? join("\n", [
    "1. AWS Console > Systems Manager > Session Manager > Start session on EC2-VPC-1",
    "2. Run:  ping ${aws_instance.ec2_2[0].private_ip}",
    "3. Replies = VPC peering works!",
  ]) : "Set create_test_instances = true in terraform.tfvars and re-apply to launch EC2 test instances."
}

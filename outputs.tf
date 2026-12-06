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

output "ec2_test_info" {
  description = "Commands to connect and test the peering"
  value       = <<-EOT

    EC2-VPC-1  public: ${aws_instance.test1.public_ip}   private: ${aws_instance.test1.private_ip}
    EC2-VPC-2  public: ${aws_instance.test2.public_ip}   private: ${aws_instance.test2.private_ip}

    STEP 1 - connect to EC2-VPC-1:
      ssh -i vpc-peering-key.pem ec2-user@${aws_instance.test1.public_ip}

    STEP 2 - inside it, ping EC2-VPC-2 over the peering:
      ping -c 4 ${aws_instance.test2.private_ip}

    Replies = VPC peering works!

    Reverse test - connect to EC2-VPC-2:
      ssh -i vpc-peering-key.pem ec2-user@${aws_instance.test2.public_ip}
      ping -c 4 ${aws_instance.test1.private_ip}
  EOT
}

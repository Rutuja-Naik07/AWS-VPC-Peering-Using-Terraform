# =============================================================================
#  main.tf  |  AWS VPC Peering - 2 VPCs, subnets, IGWs, route tables, peering
#
#      VPC-1 (10.0.0.0/16)  <---- peering ---->  VPC-2 (20.0.0.0/16)
#        Subnet-1 / IGW-1 / RT-1                   Subnet-2 / IGW-2 / RT-2
# =============================================================================

# -----------------------------------------------------------------------------
# STEP 4 | VPCs
# -----------------------------------------------------------------------------
resource "aws_vpc" "vpc1" {
  cidr_block           = var.vpc1_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "VPC-1" }
}

resource "aws_vpc" "vpc2" {
  cidr_block           = var.vpc2_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "VPC-2" }
}

# -----------------------------------------------------------------------------
# STEP 5 | Subnets
# -----------------------------------------------------------------------------
resource "aws_subnet" "subnet1" {
  vpc_id            = aws_vpc.vpc1.id
  cidr_block        = var.subnet1_cidr
  availability_zone = var.availability_zone

  tags = { Name = "Subnet-1" }
}

resource "aws_subnet" "subnet2" {
  vpc_id            = aws_vpc.vpc2.id
  cidr_block        = var.subnet2_cidr
  availability_zone = var.availability_zone

  tags = { Name = "Subnet-2" }
}

# -----------------------------------------------------------------------------
# STEP 6 | Internet Gateways
# -----------------------------------------------------------------------------
resource "aws_internet_gateway" "igw1" {
  vpc_id = aws_vpc.vpc1.id

  tags = { Name = "IGW-1" }
}

resource "aws_internet_gateway" "igw2" {
  vpc_id = aws_vpc.vpc2.id

  tags = { Name = "IGW-2" }
}

# -----------------------------------------------------------------------------
# STEP 7 | Route Tables
# -----------------------------------------------------------------------------
resource "aws_route_table" "rt1" {
  vpc_id = aws_vpc.vpc1.id

  tags = { Name = "RT-1" }
}

resource "aws_route_table" "rt2" {
  vpc_id = aws_vpc.vpc2.id

  tags = { Name = "RT-2" }
}

# -----------------------------------------------------------------------------
# STEP 8 | VPC Peering Connection (same account + same region => auto_accept)
# -----------------------------------------------------------------------------
resource "aws_vpc_peering_connection" "peer" {
  vpc_id      = aws_vpc.vpc1.id # requester
  peer_vpc_id = aws_vpc.vpc2.id # accepter
  auto_accept = true

  tags = { Name = "VPC-Peering" }
}

# -----------------------------------------------------------------------------
# STEP 9 | Routes for cross-VPC communication
# -----------------------------------------------------------------------------
resource "aws_route" "route1" {
  route_table_id            = aws_route_table.rt1.id
  destination_cidr_block    = var.vpc2_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

resource "aws_route" "route2" {
  route_table_id            = aws_route_table.rt2.id
  destination_cidr_block    = var.vpc1_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

# -----------------------------------------------------------------------------
# STEP 10 | Associate route tables with subnets
# -----------------------------------------------------------------------------
resource "aws_route_table_association" "a1" {
  subnet_id      = aws_subnet.subnet1.id
  route_table_id = aws_route_table.rt1.id
}

resource "aws_route_table_association" "a2" {
  subnet_id      = aws_subnet.subnet2.id
  route_table_id = aws_route_table.rt2.id
}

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

# =============================================================================
# STEP 16 (OPTIONAL) | EC2 test instances to prove the peering works
#   Enabled with:  create_test_instances = true
#   Access via AWS Systems Manager Session Manager (no SSH keys needed).
# =============================================================================

# ---- Internet access (needed only so SSM agent can reach AWS) ---------------
resource "aws_route" "internet1" {
  count                  = var.create_test_instances ? 1 : 0
  route_table_id         = aws_route_table.rt1.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw1.id
}

resource "aws_route" "internet2" {
  count                  = var.create_test_instances ? 1 : 0
  route_table_id         = aws_route_table.rt2.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw2.id
}

# ---- Security groups: allow ICMP (ping) from the peer VPC only --------------
resource "aws_security_group" "sg1" {
  count       = var.create_test_instances ? 1 : 0
  name        = "SG-1-peering-test"
  description = "Allow ping from VPC-2"
  vpc_id      = aws_vpc.vpc1.id

  ingress {
    description = "ICMP from VPC-2"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc2_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "SG-1" }
}

resource "aws_security_group" "sg2" {
  count       = var.create_test_instances ? 1 : 0
  name        = "SG-2-peering-test"
  description = "Allow ping from VPC-1"
  vpc_id      = aws_vpc.vpc2.id

  ingress {
    description = "ICMP from VPC-1"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = [var.vpc1_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "SG-2" }
}

# ---- IAM role so the instances can use Session Manager ----------------------
resource "aws_iam_role" "ssm" {
  count = var.create_test_instances ? 1 : 0
  name  = "${var.project_name}-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  count      = var.create_test_instances ? 1 : 0
  role       = aws_iam_role.ssm[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm" {
  count = var.create_test_instances ? 1 : 0
  name  = "${var.project_name}-ssm-profile"
  role  = aws_iam_role.ssm[0].name
}

# ---- Latest Amazon Linux 2023 AMI -------------------------------------------
data "aws_ssm_parameter" "al2023" {
  count = var.create_test_instances ? 1 : 0
  name  = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# ---- Instances --------------------------------------------------------------
resource "aws_instance" "ec2_1" {
  count                       = var.create_test_instances ? 1 : 0
  ami                         = data.aws_ssm_parameter.al2023[0].value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.subnet1.id
  vpc_security_group_ids      = [aws_security_group.sg1[0].id]
  iam_instance_profile        = aws_iam_instance_profile.ssm[0].name
  associate_public_ip_address = true

  tags       = { Name = "EC2-VPC-1" }
  depends_on = [aws_route.internet1, aws_route_table_association.a1]
}

resource "aws_instance" "ec2_2" {
  count                       = var.create_test_instances ? 1 : 0
  ami                         = data.aws_ssm_parameter.al2023[0].value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.subnet2.id
  vpc_security_group_ids      = [aws_security_group.sg2[0].id]
  iam_instance_profile        = aws_iam_instance_profile.ssm[0].name
  associate_public_ip_address = true

  tags       = { Name = "EC2-VPC-2" }
  depends_on = [aws_route.internet2, aws_route_table_association.a2]
}

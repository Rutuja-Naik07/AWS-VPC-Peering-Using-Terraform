# =============================================================================
#  ec2.tf  |  2 EC2 test instances (one in each VPC) to prove the peering works
#
#  EC2-VPC-1 (10.0.1.x)  <====== VPC Peering ======>  EC2-VPC-2 (20.0.1.x)
# =============================================================================

# -----------------------------------------------------------------------------
# SSH key pair (generated automatically, saved locally as vpc-peering-key.pem)
# -----------------------------------------------------------------------------
resource "tls_private_key" "ec2_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "ec2_key" {
  key_name   = "${var.project_name}-key"
  public_key = tls_private_key.ec2_key.public_key_openssh
}

resource "local_file" "ec2_key_pem" {
  content         = tls_private_key.ec2_key.private_key_pem
  filename        = "${path.module}/vpc-peering-key.pem"
  file_permission = "0400"
}

# -----------------------------------------------------------------------------
# Internet access so you can SSH in (peering routes from main.tf stay as-is)
# -----------------------------------------------------------------------------
resource "aws_route" "ec2_internet1" {
  route_table_id         = aws_route_table.rt1.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw1.id
}

resource "aws_route" "ec2_internet2" {
  route_table_id         = aws_route_table.rt2.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw2.id
}

# -----------------------------------------------------------------------------
# Security groups: SSH from you, ping (ICMP) from the peer VPC
# -----------------------------------------------------------------------------
resource "aws_security_group" "ec2_sg1" {
  name        = "${var.project_name}-sg-1"
  description = "SSH from allowed CIDR, ping from VPC-2"
  vpc_id      = aws_vpc.vpc1.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "Ping from VPC-2"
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

  tags = { Name = "EC2-SG-1" }
}

resource "aws_security_group" "ec2_sg2" {
  name        = "${var.project_name}-sg-2"
  description = "SSH from allowed CIDR, ping from VPC-1"
  vpc_id      = aws_vpc.vpc2.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "Ping from VPC-1"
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

  tags = { Name = "EC2-SG-2" }
}

# -----------------------------------------------------------------------------
# Latest Amazon Linux 2023 AMI (looked up automatically for your region)
# -----------------------------------------------------------------------------
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# -----------------------------------------------------------------------------
# The 2 EC2 instances
# -----------------------------------------------------------------------------
resource "aws_instance" "test1" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.ec2_instance_type
  subnet_id                   = aws_subnet.subnet1.id
  vpc_security_group_ids      = [aws_security_group.ec2_sg1.id]
  key_name                    = aws_key_pair.ec2_key.key_name
  associate_public_ip_address = true

  tags = { Name = "EC2-VPC-1" }

  depends_on = [aws_route.ec2_internet1, aws_route_table_association.a1]
}

resource "aws_instance" "test2" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.ec2_instance_type
  subnet_id                   = aws_subnet.subnet2.id
  vpc_security_group_ids      = [aws_security_group.ec2_sg2.id]
  key_name                    = aws_key_pair.ec2_key.key_name
  associate_public_ip_address = true

  tags = { Name = "EC2-VPC-2" }

  depends_on = [aws_route.ec2_internet2, aws_route_table_association.a2]
}

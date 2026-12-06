# =============================================================================
#  terraform.tfvars  |  Your values - edit freely
# =============================================================================

region            = "ap-south-1"
availability_zone = "ap-south-1a"

project_name = "vpc-peering-demo"
environment  = "dev"

# VPC-1
vpc1_cidr    = "10.0.0.0/16"
subnet1_cidr = "10.0.1.0/24"

# VPC-2  (CIDRs of peered VPCs must never overlap)
vpc2_cidr    = "20.0.0.0/16"
subnet2_cidr = "20.0.1.0/24"

# EC2 test instances
ec2_instance_type = "t3.micro"

# SECURITY: "0.0.0.0/0" lets anyone try to SSH. For better safety use your IP, e.g. "203.0.113.10/32"
allowed_ssh_cidr = "0.0.0.0/0"

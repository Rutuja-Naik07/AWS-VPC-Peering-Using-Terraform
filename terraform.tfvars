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

# Set to true to launch EC2 test instances (Step 16 of the guide).
# Remember to run `terraform destroy` afterwards to avoid charges.
create_test_instances = false
instance_type         = "t3.micro"

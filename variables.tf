# =============================================================================
#  variables.tf  |  All configurable inputs (values live in terraform.tfvars)
# =============================================================================

# ---------- General ----------------------------------------------------------
variable "region" {
  description = "AWS region where everything is created"
  type        = string
  default     = "ap-south-1"
}

variable "availability_zone" {
  description = "Availability zone used for both subnets"
  type        = string
  default     = "ap-south-1a"
}

variable "project_name" {
  description = "Project name used for tagging and naming"
  type        = string
  default     = "vpc-peering-demo"
}

variable "environment" {
  description = "Environment label used for tagging"
  type        = string
  default     = "dev"
}

# ---------- VPC 1 ------------------------------------------------------------
variable "vpc1_cidr" {
  description = "CIDR block for VPC-1"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc1_cidr))
    error_message = "vpc1_cidr must be a valid IPv4 CIDR block."
  }
}

variable "subnet1_cidr" {
  description = "CIDR block for Subnet-1 (inside VPC-1)"
  type        = string
  default     = "10.0.1.0/24"
}

# ---------- VPC 2 ------------------------------------------------------------
variable "vpc2_cidr" {
  description = "CIDR block for VPC-2 (must NOT overlap with VPC-1)"
  type        = string
  default     = "20.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc2_cidr))
    error_message = "vpc2_cidr must be a valid IPv4 CIDR block."
  }
}

variable "subnet2_cidr" {
  description = "CIDR block for Subnet-2 (inside VPC-2)"
  type        = string
  default     = "20.0.1.0/24"
}

# ---------- EC2 test instances ----------------------------------------------
variable "ec2_instance_type" {
  description = "Instance type for the 2 test EC2 instances"
  type        = string
  default     = "t3.micro"
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to SSH into the test instances. Best practice: your own IP, e.g. 203.0.113.10/32"
  type        = string
  default     = "0.0.0.0/0"
}

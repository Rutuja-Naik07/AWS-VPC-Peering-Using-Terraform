# Terraform Mini Project: AWS VPC Peering

Creates two VPCs, subnets, internet gateways, route tables and a VPC peering
connection, plus two EC2 instances so you can prove the peering works.

```
 VPC-1 10.0.0.0/16                         VPC-2 20.0.0.0/16
 ┌────────────────────────┐                ┌────────────────────────┐
 │ Subnet-1 10.0.1.0/24   │  <= Peering => │ Subnet-2 20.0.1.0/24   │
 │ IGW-1 | RT-1 | EC2-1   │                │ IGW-2 | RT-2 | EC2-2   │
 └────────────────────────┘                └────────────────────────┘
```

## Project structure
| File | Purpose |
|------|---------|
| `provider.tf` | Terraform + providers (aws, tls, local) |
| `variables.tf` | Input variables |
| `terraform.tfvars` | Your values |
| `main.tf` | VPCs, subnets, IGWs, route tables, peering, routes |
| `ec2.tf` | Key pair, security groups, 2 test EC2 instances |
| `outputs.tf` | IDs, peering status, test commands |

## Prerequisites
- Terraform >= 1.3
- AWS CLI configured (`aws configure`) with permissions for EC2/VPC
- An SSH client

## Usage
```bash
terraform init
terraform validate
terraform plan
terraform apply        # type "yes"
```

## Test the peering
After `apply`, copy the commands from the `ec2_test_info` output:
```bash
ssh -i vpc-peering-key.pem ec2-user@<EC2-VPC-1 PUBLIC IP>
ping -c 4 <EC2-VPC-2 PRIVATE IP>
```
Ping replies = VPC peering works.

## Clean up (avoid charges)
```bash
terraform destroy
```

## Security notes
- `allowed_ssh_cidr` defaults to `0.0.0.0/0` for easy testing. Set it to your own IP (`x.x.x.x/32`) in `terraform.tfvars`.
- The generated `vpc-peering-key.pem` and the Terraform state file contain the private key. They are git-ignored; never commit them.
- Peered VPC CIDRs must not overlap; peering is not transitive; `auto_accept` only works within the same account and region.

## Learning outcomes
AWS networking, VPC architecture, route tables and peering, Terraform basics, Infrastructure as Code.

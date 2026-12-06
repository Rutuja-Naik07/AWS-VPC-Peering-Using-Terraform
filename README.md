# Terraform Mini Project: VPC Peering (AWS)

Creates two VPCs, subnets, internet gateways, route tables and a VPC peering
connection so resources in both VPCs can talk over private IPs.

```
 VPC-1 10.0.0.0/16                      VPC-2 20.0.0.0/16
 ┌───────────────────┐                  ┌───────────────────┐
 │ Subnet-1 10.0.1.0/24│ <== Peering ==> │ Subnet-2 20.0.1.0/24│
 │ IGW-1  |  RT-1    │                  │ IGW-2  |  RT-2    │
 └───────────────────┘                  └───────────────────┘
```

## Files
| File | Purpose |
|------|---------|
| `provider.tf` | Terraform + AWS provider |
| `variables.tf` | Input variable definitions |
| `terraform.tfvars` | Your values |
| `main.tf` | All resources |
| `outputs.tf` | IDs, peering status, test instructions |

## Prerequisites
Terraform >= 1.3, AWS CLI configured (`aws configure`), an AWS account.

## Usage
```bash
terraform init        # download providers
terraform validate    # check syntax
terraform plan        # preview
terraform apply       # type "yes"
terraform destroy     # clean up
```

## Test connectivity
1. Set `create_test_instances = true` in `terraform.tfvars`
2. `terraform apply`
3. Open **Systems Manager > Session Manager**, start a session on `EC2-VPC-1`
4. Run the ping command shown in the `test_instructions` output
5. `terraform destroy` when finished (avoid charges)

## Notes
- Peered VPC CIDRs must not overlap.
- Peering is not transitive.
- `auto_accept = true` works for same account + same region only.

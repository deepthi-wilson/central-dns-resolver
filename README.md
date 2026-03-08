# Central DNS Resolver Infrastructure

This Terraform project provisions a **centralized DNS resolution** architecture in an AWS **Network Account**, enabling all spoke VPCs (via VPC sharing or Transit Gateway) to resolve:

1. **EC2 PrivateLink endpoint** (`ec2.amazonaws.com`) via a Private Hosted Zone (PHZ)
2. On-premises DNS via **Outbound Resolver Endpoints**
3. Cloud DNS queries from on-premises via **Inbound Resolver Endpoints**

---

## Architecture

```
On-Premises                AWS Network Account (Hub)              Spoke VPCs
   │                       ┌────────────────────────────┐
   │◄──────────────────────│  Inbound Resolver Endpoint  │
   │                       │  (forwards queries to R53)  │
   │──────────────────────►│  Outbound Resolver Endpoint │──────► On-Prem DNS
   │                       │                             │
   │                       │  Private Hosted Zone         │
   │                       │  ec2.amazonaws.com          │◄────── Spoke VPCs (assoc)
   │                       │  → ec2.{region}.amazonaws.. │         (RAM shared PHZ
   │                       │    CNAME → VPC Endpoint DNS │          or direct assoc)
   │                       │                             │
   │                       │  Resolver Rule (FORWARD)    │──────► Spoke VPCs (assoc)
   │                       └────────────────────────────┘
```

---

## Project Structure

```
central-dns-resolver/
├── README.md
├── versions.tf                          # Provider and Terraform version constraints
├── variables.tf                         # Root-level variables
├── locals.tf                            # Local value computations
├── main.tf                              # Root module orchestration
├── outputs.tf                           # Root outputs
├── modules/
│   ├── resolver_endpoints/              # Inbound & Outbound R53 Resolver Endpoints
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── private_hosted_zone/             # PHZ for ec2.amazonaws.com + R53 records
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── resolver_rules/                  # Forwarding rules + RAM sharing + VPC association
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/
    └── network-account/
        ├── main.tf                      # Environment-specific instantiation
        ├── variables.tf
        ├── outputs.tf
        ├── terraform.tfvars.example     # Example values
        └── backend.tf                   # S3 remote state backend
```

---

## Prerequisites

- AWS CLI configured with credentials for the **Network Account**
- Terraform >= 1.5
- An existing **Network VPC** in the Network Account (for resolver endpoint ENIs)
- At least 2 subnets in different AZs for resolver endpoints (AWS requirement)
- A **VPC Interface Endpoint** for EC2 (`com.amazonaws.{region}.ec2`) already created in the Network VPC
- RAM (Resource Access Manager) enabled for the AWS Organization

---

## Usage

```bash
cd environments/network-account

cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

terraform init
terraform plan
terraform apply
```

---

## Key Design Decisions

| Decision | Rationale |
|---|---|
| Centralized endpoints in Network Account | Single set of ENIs reduces cost; all VPCs forward via TGW/RAM |
| PHZ for `ec2.amazonaws.com` | Overrides public DNS so `ec2.{region}.amazonaws.com` resolves to the PrivateLink endpoint IP |
| Wildcard CNAME in PHZ | Catches all regional EC2 API subdomains |
| Outbound endpoint in hub VPC | On-prem forwarding rules are managed centrally and shared via RAM |
| RAM-shared resolver rules | Spoke VPCs associate once; no per-VPC endpoint duplication |

---

## Terraform Resources Created

| Resource | Count |
|---|---|
| `aws_route53_resolver_endpoint` (INBOUND) | 1 |
| `aws_route53_resolver_endpoint` (OUTBOUND) | 1 |
| `aws_security_group` (resolver) | 2 |
| `aws_route53_zone` (PHZ) | 1 |
| `aws_route53_record` (CNAME/A) | 2+ |
| `aws_route53_zone_association` | N (one per spoke VPC) |
| `aws_route53_resolver_rule` (FORWARD) | 1+ |
| `aws_route53_resolver_rule_association` | N (one per spoke VPC) |
| `aws_ram_resource_share` | 1 |
| `aws_ram_resource_association` | 1 |
| `aws_ram_principal_association` | 1 (Org or accounts) |

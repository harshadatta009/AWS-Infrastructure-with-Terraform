# AWS Infrastructure with Terraform

Production-grade AWS infrastructure provisioned with Terraform using a fully modular architecture. Covers VPC networking, EC2 with Auto Scaling, IAM roles, RDS, and EKS — with separate S3/DynamoDB state backends.

---

## Architecture Overview

![AWS Infrastructure Architecture](diagram.png)

> Highly available three-tier infrastructure across two Availability Zones — provisioned entirely with Terraform modular configuration.

<details>
<summary>Text representation (fallback)</summary>

```
┌─────────────────────────────────────────────────────────────────┐
│  AWS Region (us-east-1)                                         │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │  VPC  10.0.0.0/16                                        │   │
│  │                                                          │   │
│  │  ┌─────────────────┐   ┌─────────────────┐              │   │
│  │  │  Public Subnets │   │  Private Subnets│              │   │
│  │  │  10.0.1/2.0/24  │   │  10.0.3/4.0/24  │              │   │
│  │  │  IGW + NAT GW   │   │  EC2 ASG + EKS  │              │   │
│  │  └─────────────────┘   └─────────────────┘              │   │
│  │                                                          │   │
│  │  ┌─────────────────┐   ┌─────────────────┐              │   │
│  │  │  Intra Subnets  │   │  RDS (Private)  │              │   │
│  │  │  10.0.5/6.0/24  │   │  PostgreSQL/    │              │   │
│  │  │  EKS ctrl-plane │   │  MySQL          │              │   │
│  │  └─────────────────┘   └─────────────────┘              │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                 │
│  State Backend: S3 (versioned, encrypted) + DynamoDB (locking) │
└─────────────────────────────────────────────────────────────────┘
```

</details>

---

## Project Structure

```
.
├── bootstrap/                  # One-time: provisions S3 + DynamoDB for state
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
│
├── modules/
│   ├── networking/             # VPC, subnets, IGW, NAT GW, flow logs
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── iam/                    # EC2, EKS cluster, node, admin, CI/CD roles
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── compute/                # ALB, Launch Template, ASG, security groups
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── database/               # RDS instance, subnet group, parameter group
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── eks/                    # EKS cluster, node group, add-ons, KMS
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── main.tf                     # Root module — wires all modules together
├── providers.tf                # AWS + Kubernetes + Helm providers, S3 backend
├── variables.tf                # All root-level input variables
├── outputs.tf                  # Key outputs (ALB DNS, EKS endpoint, etc.)
├── terraform.tfvars.example    # Template — copy to terraform.tfvars
└── .gitignore
```

---

## Modules

| Module | Resources |
|---|---|
| **networking** | VPC, 2 public / 2 private / 2 intra subnets, IGW, NAT GW, route tables, VPC flow logs |
| **iam** | EC2 role + instance profile, EKS cluster role, EKS node role, EKS admin role, CI/CD role, account password policy |
| **compute** | ALB SG, EC2 SG, ALB, target group, listener, Launch Template (AL2023 + Nginx), ASG |
| **database** | RDS SG, DB subnet group, parameter group, RDS instance (PostgreSQL or MySQL) |
| **eks** | KMS key, EKS cluster, managed node group, access entries, CoreDNS / kube-proxy / VPC CNI / EBS CSI add-ons, CloudWatch log group |

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- AWS CLI v2 configured (`aws configure`)
- `kubectl` (for EKS access)

---

## Step 1 — Bootstrap the State Backend

Run this **once** per AWS account. It creates the S3 bucket and DynamoDB table used by all other workspaces.

```bash
cd bootstrap
terraform init
terraform apply -var="aws_account_id=<YOUR_ACCOUNT_ID>" -var="project_name=myapp"
```

Copy the `state_bucket_name` output into `providers.tf`:

```hcl
backend "s3" {
  bucket         = "<state_bucket_name from output>"
  key            = "infra/terraform.tfstate"
  region         = "us-east-1"
  encrypt        = true
  dynamodb_table = "terraform-state-lock"
}
```

---

## Step 2 — Deploy the Infrastructure

```bash
# Return to the root
cd ..

# Copy and fill in your variables
cp terraform.tfvars.example terraform.tfvars

# Initialise (downloads providers, configures backend)
terraform init

# Preview
terraform plan

# Deploy
terraform apply
```

---

## Step 3 — Connect to EKS

```bash
# The exact command is in the output
terraform output eks_kubeconfig_command

# Example:
aws eks update-kubeconfig --region us-east-1 --name myapp-dev-eks

# Verify
kubectl get nodes
```

---

## Key Outputs

| Output | Description |
|---|---|
| `alb_dns_name` | Public DNS of the ALB — open in browser |
| `eks_cluster_name` | EKS cluster name |
| `eks_cluster_endpoint` | EKS API server URL (sensitive) |
| `eks_kubeconfig_command` | CLI command to configure kubectl |
| `db_endpoint` | RDS connection endpoint (sensitive) |
| `eks_admin_role_arn` | IAM role ARN for EKS admin access |
| `ec2_instance_profile_name` | EC2 instance profile name |

---

## Separate State Backends per Module (Advanced)

For larger teams, each module can have its own isolated state file. Use `-backend-config` at init time:

```bash
# Networking state
terraform init -backend-config="key=networking/terraform.tfstate"

# EKS state
terraform init -backend-config="key=eks/terraform.tfstate"
```

Or use Terraform workspaces:

```bash
terraform workspace new staging
terraform workspace select staging
terraform apply
```

---

## Production Hardening Checklist

- [ ] Set `db_multi_az = true`
- [ ] Set `deletion_protection = true` on RDS
- [ ] Set `enable_deletion_protection = true` on ALB
- [ ] Set `endpoint_public_access = false` on EKS and use a bastion/VPN
- [ ] Store `db_username` / `db_password` in AWS Secrets Manager
- [ ] Add HTTPS listener to ALB with ACM certificate
- [ ] Enable AWS WAF on the ALB
- [ ] Add a second NAT Gateway for AZ redundancy
- [ ] Replace OIDC-less CI/CD role with GitHub Actions OIDC federation
- [ ] Enable GuardDuty and Security Hub

---

## Teardown

```bash
terraform destroy
```

> The bootstrap S3 bucket has `force_destroy = false`. Empty it manually before destroying the bootstrap stack.

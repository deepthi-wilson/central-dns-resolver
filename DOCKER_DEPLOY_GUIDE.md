# 🐳 Deploying Central DNS Resolver with Docker Desktop (Securely)

> **Important:** This is a **Terraform project** targeting AWS.
> Docker Desktop is used as a **secure, reproducible execution environment** for Terraform.
> All secrets stay inside the container process — nothing is written to disk.

---

## Architecture Overview

```
Your Windows Host
│
├── AWS credentials  ──(env vars, never on disk)──►  Docker Container
│                                                          │
├── terraform.tfvars ──(bind mount, read-only)──────►  hashicorp/terraform image
│                                                          │
└── .terraform/, state  ◄──(bind mount, writable)─────  terraform apply
                                                           │
                                                           ▼
                                                       AWS APIs (Route53, RAM, etc.)
```

---

## Prerequisites

| Tool | Purpose |
|------|---------|
| Docker Desktop | Container runtime — must be running |
| AWS CLI (optional) | For `aws sso login` if using SSO |
| `terraform.tfvars` | Your actual environment values (Step 1) |

---

## Step 1 — Create `terraform.tfvars`

Copy the example file and fill in your real values:

```powershell
cd "c:\Users\deept_ah17bio\.gemini\antigravity\scratch\central-dns-resolver\environments\network-account"
Copy-Item terraform.tfvars.example terraform.tfvars
notepad terraform.tfvars
```

Fill in:
- `hub_vpc_id` — your Network Account Hub VPC ID
- `resolver_subnet_ids` — at least 2 subnet IDs in different AZs
- `spoke_vpc_ids` — your spoke VPC map
- `ec2_vpc_endpoint_dns_name` — from the AWS Console → VPC → Endpoints
- `on_prem_dns_ips` / `on_prem_dns_domains` — or leave as `[]`
- `share_resolver_rules_with_org` — your Org ARN, or `null`

> ⚠️ **Never commit `terraform.tfvars`** — it's already in `.gitignore`.

---

## Step 2 — Update `backend.tf`

Edit `environments/network-account/backend.tf` with your real S3 bucket details:

```hcl
terraform {
  backend "s3" {
    bucket         = "YOUR-REAL-STATE-BUCKET"
    key            = "central-dns/network-account/terraform.tfstate"
    region         = "eu-west-1"
    encrypt        = true
    dynamodb_table = "YOUR-REAL-LOCK-TABLE"
  }
}
```

> 💡 If testing locally without an S3 backend, comment out the `backend "s3"` block to use local state. **Don't use local state in production.**

---

## Step 3 — Set AWS Credentials (Secure)

### Option A: Environment Variables (Recommended for quick runs)

Set credentials **only for the current PowerShell session** — never written to disk:

```powershell
$env:AWS_ACCESS_KEY_ID     = "AKIAIOSFODNN7EXAMPLE"
$env:AWS_SECRET_ACCESS_KEY = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
$env:AWS_SESSION_TOKEN     = "..."        # Only for STS / SSO temporary credentials
$env:AWS_DEFAULT_REGION    = "eu-west-1"
```

### Option B: AWS SSO (Best for developers)

```powershell
aws configure sso                         # One-time setup
aws sso login --profile my-network-account-profile
$env:AWS_PROFILE = "my-network-account-profile"
```

### ❌ Never Do This

```powershell
# BAD — hardcoded credentials, risk of git commit
$env:AWS_SECRET_ACCESS_KEY = "hardcoded-secret-never-do-this"
```

---

## Step 4 — Build the Docker Image

```powershell
cd "c:\Users\deept_ah17bio\.gemini\antigravity\scratch\central-dns-resolver"
docker compose build
```

---

## Step 5 — Deployment Workflow

### 5a. Initialise (download providers + configure S3 backend)

```powershell
docker compose run --rm init
```

### 5b. Validate (syntax check — no AWS calls needed)

```powershell
docker compose run --rm validate
```

### 5c. Plan (always review before applying!)

```powershell
docker compose run --rm plan
```

Review the output:
- ✅ Inbound & Outbound Resolver Endpoints being created
- ✅ Private Hosted Zone `ec2.amazonaws.com` being created
- ✅ CNAME record pointing to your VPC Endpoint DNS name
- ✅ RAM share configured with your Org ARN

### 5d. Apply (makes real changes to AWS)

```powershell
docker compose run --rm apply
```

> ⚠️ **This creates real AWS resources with real costs.** Always run `plan` first.

---

## All Commands at a Glance

```powershell
# Set credentials (replace with real values)
$env:AWS_ACCESS_KEY_ID     = "AKIA..."
$env:AWS_SECRET_ACCESS_KEY = "..."
$env:AWS_SESSION_TOKEN     = "..."
$env:AWS_DEFAULT_REGION    = "eu-west-1"

# Navigate to project root
cd "c:\Users\deept_ah17bio\.gemini\antigravity\scratch\central-dns-resolver"

# Build image
docker compose build

# Run Terraform workflow
docker compose run --rm init
docker compose run --rm validate
docker compose run --rm plan
docker compose run --rm apply

# If you need an interactive shell inside the container:
docker compose run --rm shell
```

---

## Security Checklist

| # | Check | Status |
|---|-------|--------|
| 1 | No secrets hardcoded in `Dockerfile` or `docker-compose.yml` | ✅ Env var passthrough only |
| 2 | `terraform.tfvars` not committed to git | ✅ In `.gitignore` |
| 3 | Terraform Docker image pinned to specific version | ✅ `hashicorp/terraform:1.7.5` |
| 4 | Container runs as non-root user | ✅ `terraform` user in Dockerfile |
| 5 | `no-new-privileges` security option set | ✅ In `docker-compose.yml` |
| 6 | Terraform modules mounted read-only | ✅ `read_only: true` on module volumes |
| 7 | S3 state backend encrypted | ✅ `encrypt = true` in `backend.tf` |
| 8 | DynamoDB locking prevents concurrent applies | ✅ `dynamodb_table` in `backend.tf` |
| 9 | Plan binary excluded from git | ✅ `tfplan` in `.gitignore` |
| 10 | Use short-lived credentials (STS/SSO) where possible | ✅ Recommended in Step 3 |

---

## Troubleshooting

### `Error: No valid credential sources found`
Your AWS env vars are not set, or were set in a **different** PowerShell window.
Re-set them in the **same** terminal session you're running `docker compose run` from.

### `Error acquiring the state lock`
Another process holds the DynamoDB lock. Check the Lock table in the AWS Console,
or run (with caution): `docker compose run --rm shell` then `terraform force-unlock <LOCK_ID>`

### `Error: dial tcp: lookup ...amazonaws.com`
The container can't reach AWS. Check Docker Desktop network settings.
If behind a corporate proxy, add to `docker-compose.yml`:
```yaml
environment:
  - HTTPS_PROXY=http://your-proxy:3128
  - NO_PROXY=localhost,127.0.0.1
```

### Terraform version mismatch
Update the `FROM hashicorp/terraform:X.Y.Z` line in `Dockerfile` to a version that
satisfies the `>= 1.5.0` constraint in `versions.tf`.
Check available tags at: https://hub.docker.com/r/hashicorp/terraform/tags

---

## Project File Structure

```
central-dns-resolver/
├── Dockerfile                        ← Secure Terraform runner image
├── docker-compose.yml                ← init / validate / plan / apply services
├── DOCKER_DEPLOY_GUIDE.md            ← This file
├── .gitignore                        ← Protects tfvars, tfplan, .terraform/
├── environments/
│   └── network-account/
│       ├── backend.tf                ← Edit: S3 bucket + DynamoDB table
│       ├── terraform.tfvars          ← Create from example, NEVER commit
│       ├── terraform.tfvars.example  ← Safe template (committed)
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── modules/
│   ├── private_hosted_zone/
│   ├── resolver_endpoints/
│   └── resolver_rules/
├── main.tf
├── variables.tf
├── locals.tf
└── outputs.tf
```

# ☁️ Terraform AWS Infrastructure

<p align="center">
  <img src="https://img.shields.io/badge/Terraform-Infrastructure%20as%20Code-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" alt="Terraform"/>
  <img src="https://img.shields.io/badge/AWS-Cloud%20Infrastructure-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white" alt="AWS"/>
  <img src="https://img.shields.io/badge/Language-HCL-blue?style=for-the-badge" alt="HCL"/>
  <img src="https://img.shields.io/badge/Portfolio-DevOps-success?style=for-the-badge" alt="DevOps Portfolio"/>
</p>

Reusable Terraform modules and independent AWS projects, with S3 remote state.

👨‍💻 **Praful Gadbail** · DevOps | AWS | Terraform · [GitHub](https://github.com/prafulgadbail-devops)

## 🏗️ Architecture

![Terraform AWS infrastructure architecture](docs/architecture/aws-infrastructure.svg)

## 🔄 Terraform Workflow

The same steps run once in `bootstrap/`, then in every project folder.

| Step | Command | What it does |
|---|---|---|
| 1 | `terraform init` | Downloads providers and modules, connects the S3 backend |
| 2 | `terraform fmt -recursive` | Formats the code to the standard style |
| 3 | `terraform validate` | Checks syntax and references, makes no AWS calls |
| 4 | `terraform plan -out=tfplan` | Previews what will be created, changed or destroyed |
| 5 | `terraform apply tfplan` | Applies exactly the plan that was reviewed |

## 🧠 Design Decisions

| Decision | Reason |
|---|---|
| 🪣 Separate `bootstrap/` | The state bucket must exist before any project can use it |
| 🗂️ One state file per project | Keeps each project's changes isolated |
| 🔒 S3 native locking (`use_lockfile`) | Prevents concurrent writes without a DynamoDB table |
| 🧩 Shared `modules/` | Write once, reuse across projects |
| 🛡️ EKS Pod Identity over IRSA | No OIDC provider per cluster, simpler IAM binding for ALB Controller and Loki |


## 📂 Structure

```text
.
├── bootstrap/   # one-time: creates the S3 state bucket
├── modules/     # reusable building blocks (reserved for custom modules)
├── projects/    # deployable configurations, one state each
└── docs/        # diagrams
```

## ✅ Progress

**Bootstrap**
- [x] S3 state bucket with versioning, encryption and native locking
- [x] Bootstrap state migrated to the remote backend

**Projects**
- [x] `pgmart` — VPC, EKS, RDS, ECR, S3, IAM (Pod Identity for ALB Controller and Loki)

**Modules (via AWS registry)**
- [x] `vpc` — `terraform-aws-modules/vpc/aws`
- [x] `eks` — `terraform-aws-modules/eks/aws`
- [x] `rds` — `terraform-aws-modules/rds/aws`
- [x] `ecr` — `terraform-aws-modules/ecr/aws`
- [x] `s3` — `terraform-aws-modules/s3-bucket/aws`

## 🚀 Projects

Each project is an independent configuration in `projects/` with its own state file.

| Project | State key | Status |
|---|---|---|
| 📁 `pgmart` | `pgmart/terraform.tfstate` | 🚧 In development |

## ⚙️ Usage

**Prerequisites:** Terraform `>= 1.10.0`, AWS CLI, an AWS account with suitable IAM permissions.

**Bootstrap (once)**

```bash
cd bootstrap
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

**Deploy a project**

```bash
cd projects/pgmart
terraform init
terraform fmt -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

**Remove a project's resources**

```bash
terraform destroy
```

## 🔐 Security Practices

- 🪣 State bucket: versioning, encryption, public access blocked, HTTPS and TLS 1.2+ only
- 🙈 State and plan files are kept out of Git
- 📌 Provider versions pinned, `.terraform.lock.hcl` committed
- 🔑 No AWS credentials or secrets in the repository
- 🔑 RDS master password managed by AWS Secrets Manager (no plaintext in code or state)

## ©️ Copyright

Copyright © 2026 Praful Gadbail. All Rights Reserved.

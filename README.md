# EKS + Karpenter POC (Spot + Graviton)

This repository provisions:
- A new dedicated VPC
- An EKS cluster (Kubernetes 1.34)
- A small "system" managed node group (Graviton on-demand) for bootstrapping
- Karpenter installed via Helm (OCI)
- Two Karpenter NodePools:
  - amd64 Spot
  - arm64 (Graviton) Spot

## Prereqs
- Terraform >= 1.6
- AWS credentials with permissions to create VPC/EKS/IAM
- kubectl + awscli

## Deploy
```bash
terraform init
terraform apply
# Client A AWS EKS Infrastructure

Terraform configuration for the Client A AWS EKS environment.

This repository contains client-specific configuration and consumes versioned reusable infrastructure modules from the shared Terraform AWS EKS platform repository.

---

## Architecture

```text
Client A Configuration
    |
    ▼
Shared Network Module
    |
    ├── VPC
    ├── Public Subnets
    ├── Private Subnets
    └── NAT / Routing
    |
    ▼
Shared EKS Module
    |
    ├── Amazon EKS
    ├── Managed Node Group
    ├── Amazon VPC CNI
    ├── kube-proxy
    └── CoreDNS
```

---

## Repository Structure

```text
client-a-infrastructure/
├── dev/
│   ├── main.tf
│   ├── providers.tf
│   ├── variables.tf
│   ├── terraform.tfvars.example
│   └── .terraform.lock.hcl
│
└── README.md
```

---

## Shared Platform Modules

The environment consumes the shared platform modules using a version tag:

```text
terraform-aws-eks-platform-modules v1.0.0
```

### Network Module

```hcl
module "network" {
  source = "git::https://github.com/YOUR-GITHUB-USERNAME/terraform-aws-eks-platform-modules.git//modules/network?ref=v1.0.0"

  # Client A configuration
}
```

### EKS Module

```hcl
module "eks" {
  source = "git::https://github.com/YOUR-GITHUB-USERNAME/terraform-aws-eks-platform-modules.git//modules/eks?ref=v1.0.0"

  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnet_ids

  # Client A configuration
}
```

---

## Development Environment

Example configuration:

```hcl
project_name = "client-a"
environment  = "dev"
aws_region   = "us-east-1"

vpc_cidr = "10.10.0.0/16"

public_subnet_cidrs = [
  "10.10.1.0/24",
  "10.10.2.0/24"
]

private_subnet_cidrs = [
  "10.10.11.0/24",
  "10.10.12.0/24"
]

availability_zones = [
  "us-east-1a",
  "us-east-1b"
]

create_nat_gateway = true

kubernetes_version = "1.33"

node_instance_types = [
  "t3.small"
]

node_min_size     = 1
node_max_size     = 1
node_desired_size = 1
```

---

## Deploy

### Authenticate to AWS

```bash
aws sso login --profile terraform-lab
```

### Initialize Terraform

```bash
terraform init
```

### Validate Configuration

```bash
terraform fmt
terraform validate
```

### Review Planned Changes

```bash
terraform plan
```

### Deploy Infrastructure

```bash
terraform apply
```

---

## Kubernetes Access

Configure kubectl access to the EKS cluster:

```bash
aws eks update-kubeconfig \
  --region us-east-1 \
  --name client-a-dev-eks \
  --profile terraform-lab
```

Verify worker nodes:

```bash
kubectl get nodes
```

Verify EKS system workloads:

```bash
kubectl get pods -n kube-system
```

Expected workloads include:

- aws-node
- coredns
- kube-proxy

---

## Destroy

For temporary development environments:

```bash
terraform destroy
```

Always review the destruction plan before confirming.

---

## Security Considerations

Do not commit any of the following to source control:

- Terraform state files (`*.tfstate`)
- AWS credentials
- kubeconfig files
- Secrets or sensitive configuration values

Use AWS IAM Identity Center (AWS SSO) and secure secret management practices for all environments.

---

## Versioning

Infrastructure modules are consumed using Git version tags.

Example:

```text
terraform-aws-eks-platform-modules v1.0.0
```

When a new platform version is released, update the module reference:

```hcl
source = "git::https://github.com/YOUR-GITHUB-USERNAME/terraform-aws-eks-platform-modules.git//modules/eks?ref=v1.1.0"
```

---

## Prerequisites

- Terraform >= 1.x
- AWS CLI v2
- Kubectl
- AWS IAM Identity Center (AWS SSO) access
- Access to the shared Terraform platform modules repository

---

## Workflow

```text
terraform fmt
        │
        ▼
terraform validate
        │
        ▼
terraform plan
        │
        ▼
terraform apply
        │
        ▼
aws eks update-kubeconfig
        │
        ▼
kubectl get nodes
```
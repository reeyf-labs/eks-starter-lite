# EKS Starter (Lite)

A clean, cost-aware Terraform baseline for running Amazon EKS as a small team.
Free and MIT licensed.

> **Status: work in progress.** The state bucket and VPC are ready. The EKS cluster is next.
> Watch or star the repo to follow along.

## What you get

| Piece | What it does | Cost-aware choice |
| --- | --- | --- |
| `bootstrap/` | S3 bucket for Terraform state, versioned and encrypted | Native S3 locking, so no DynamoDB table to pay for |
| `infra/` VPC | 3 AZs, large private subnets for pods, small public subnets for load balancers | One shared NAT gateway in dev, one per AZ in prod (a single flag) |
| `infra/` S3 endpoint | Routes S3 and ECR image-layer traffic privately | Free, and skips NAT data charges ($0.045/GB) |
| Subnet tags | Ready for the AWS Load Balancer Controller and Karpenter | No re-tagging later |

## Before you start

- Terraform 1.10 or newer
- AWS CLI v2, signed in to the account you want to use (`aws sts get-caller-identity` should work)
- Don't use your AWS root user's access keys. Use IAM Identity Center (`aws configure sso`) or an IAM user with MFA

## What it costs

The state bucket costs pennies a month. **The VPC costs about $35/month while it exists**, almost all of it the NAT gateway
($0.045/hour plus $0.045/GB of traffic, and $0.005/hour for its public IP). Destroy it when you're not using it (see Teardown).

Prices are us-east-1 list prices; other regions are a little higher.

## Quickstart

### 1. Create the state bucket (once per AWS account)

```bash
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
terraform -chdir=bootstrap output -raw backend_hcl
```

Copy that output into `infra/backend.hcl`.

### 2. Configure

```bash
cp infra/terraform.tfvars.example infra/terraform.tfvars
```

Edit `infra/terraform.tfvars` if you want a different region, name or CIDR.
Keep `region` the same as the state bucket's.

### 3. Deploy the network

```bash
terraform -chdir=infra init -backend-config=backend.hcl
terraform -chdir=infra plan -out=tfplan
terraform -chdir=infra apply tfplan
```

## Teardown

```bash
terraform -chdir=infra destroy
```

This removes the VPC and NAT gateway, which stops almost all of the cost.
Leave `bootstrap/` in place if you plan to redeploy: it holds your state.
To remove everything, empty the state bucket in the S3 console, then run `terraform -chdir=bootstrap destroy`.

## Roadmap

- [x] Remote state with native locking
- [x] Cost-aware VPC
- [ ] EKS cluster with managed Graviton nodes and a private API endpoint
- [ ] Teardown script and cost checklist

## The full kit

This Lite repo is the free foundation of the **Reeyf EKS Starter Kit**, which adds RDS, core add-ons
(ALB controller, cert-manager, external-dns, Karpenter, External Secrets), Prometheus and Grafana with
alerts, CI/CD pipelines, an upgrade runbook and a line-by-line cost guide.

Join the waitlist for the launch discount: [reeyf.com](https://reeyf.com)

## License

MIT

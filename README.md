# EKS Starter (Lite)

A clean, cost-aware Terraform baseline for running Amazon EKS as a small team.
Free and MIT licensed.

Empty AWS account to a working EKS cluster in about 20 minutes, with the cost traps designed out.

## What you get

| Piece | What it does | Cost-aware choice |
| --- | --- | --- |
| `bootstrap/` | S3 bucket for Terraform state, versioned and encrypted | Native S3 locking, so no DynamoDB table to pay for |
| VPC | 3 AZs, large private subnets for pods, small public subnets for load balancers | One shared NAT gateway in dev, one per AZ in prod (a single flag) |
| S3 gateway endpoint | Routes S3 and ECR image-layer traffic privately | Free, and skips NAT data charges ($0.045/GB) |
| EKS cluster | Managed control plane with VPC CNI, CoreDNS, kube-proxy and Pod Identity agent | Pinned version, so you upgrade before extended support ($0.60/hour) kicks in |
| Node group | 2 x t4g.medium Graviton (Arm) nodes, scaling 1 to 3 | Graviton is cheaper than the x86 equivalent |
| API access | Private endpoint for nodes, public endpoint locked to your IP | Node-to-API traffic never touches NAT, so no surprise data charges |
| Encryption | Kubernetes secrets encrypted with EKS's AWS-owned key | No customer-managed KMS key at $1/month |
| Control plane logs | Off by default, one flag to turn on | CloudWatch charges per GB ingested |
| Subnet tags | Ready for the AWS Load Balancer Controller and Karpenter | No re-tagging later |

Tested December 2026: Terraform 1.17, AWS provider 6.75, EKS 1.37, eu-west-2.

## What it costs

| Item | Per hour | Per month |
| --- | --- | --- |
| EKS control plane | $0.10 | ~$73 |
| 2 x t4g.medium nodes | ~$0.07 | ~$49 |
| NAT gateway + public IP | ~$0.05 | ~$36 + $0.045/GB |
| Node disks, state bucket | pennies | ~$4 |
| **Total** | **~$0.22** | **~$160** |

us-east-1 list prices; other regions are a little higher. A 1-hour test session costs about 25 cents.
**Destroy it when you're not using it** (see Teardown).

## Before you start

- Terraform 1.10 or newer
- AWS CLI v2, signed in (`aws sts get-caller-identity` should work)
- kubectl
- Don't use your AWS root user's access keys. Use IAM Identity Center (`aws configure sso`) or an IAM user with MFA

## Quickstart

### 1. Create the state bucket (once per AWS account)

```bash
terraform -chdir=bootstrap init
terraform -chdir=bootstrap apply
terraform -chdir=bootstrap output -raw backend_hcl > infra/backend.hcl
```

### 2. Configure

```bash
cp infra/terraform.tfvars.example infra/terraform.tfvars
```

Set at least these two in `infra/terraform.tfvars`:

```hcl
kubernetes_version = "1.37"                 # aws eks describe-cluster-versions --default-only
admin_cidrs        = ["203.0.113.10/32"]    # your IP: curl -s https://checkip.amazonaws.com
```

Keep `region` the same as the state bucket's.

### 3. Deploy

```bash
terraform -chdir=infra init -backend-config=backend.hcl
terraform -chdir=infra plan -out=tfplan
terraform -chdir=infra apply tfplan
```

Takes 15 to 20 minutes, most of it the EKS control plane.

### 4. Connect

```bash
aws eks update-kubeconfig --region eu-west-2 --name eks-starter-dev
kubectl get nodes
```

You should see 2 nodes with STATUS `Ready`.

If kubectl times out later, your IP has probably changed: update `admin_cidrs` and run `apply` again.

## Teardown

```bash
terraform -chdir=infra destroy
```

Removes the cluster, nodes, VPC and NAT gateway, which stops almost all of the cost (10 to 15 minutes).
Leave `bootstrap/` in place if you plan to redeploy: it holds your state.
To remove everything, empty the state bucket in the S3 console, then run `terraform -chdir=bootstrap destroy`.

## Going to production

Change these in `terraform.tfvars`:

| Setting | Dev (default) | Prod |
| --- | --- | --- |
| `single_nat_gateway` | `true` | `false` (one NAT per AZ, survives an AZ outage) |
| `enable_control_plane_logs` | `false` | `true` |
| `node_min_size` / `node_desired_size` | 1 / 2 | 2 / 3 or more |

## Roadmap

- [x] Remote state with native locking
- [x] Cost-aware VPC
- [x] EKS cluster with Graviton managed nodes and a private API endpoint
- [ ] One-command deploy and teardown scripts
- [ ] Cost checklist

## The full kit

This Lite repo is the free foundation of the **Reeyf EKS Starter Kit**, which adds RDS, core add-ons
(ALB controller, cert-manager, external-dns, Karpenter, External Secrets), Prometheus and Grafana with
alerts, CI/CD pipelines, an upgrade runbook and a line-by-line cost guide.

Join the waitlist for the launch discount: [reeyf.com](https://reeyf.com)

## License

MIT

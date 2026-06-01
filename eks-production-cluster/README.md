# eks-production-cluster

Production-grade Kubernetes on Amazon EKS using Terraform, Helm, GitHub Actions OIDC, IRSA, ALB ingress, and Prometheus/Grafana monitoring.

## Architecture

```mermaid
flowchart TB
    internet([Internet])

    subgraph ci["CI/CD"]
        gh[GitHub Actions OIDC]
        tf[Terraform]
        gh --> tf
    end

    subgraph state["Remote State"]
        s3[(S3 Bucket)]
        ddb[(DynamoDB Lock Table)]
    end

    tf --> s3
    tf --> ddb

    subgraph aws["AWS Region"]
        subgraph vpc["VPC  —  3 Availability Zones"]
            subgraph pub["Public Subnets"]
                igw[Internet Gateway]
                nat[NAT Gateway]
                alb[Application Load Balancer]
            end

            subgraph priv["Private Subnets"]
                subgraph eks["EKS Cluster"]
                    subgraph ng["Managed Node Group"]
                        subgraph app_ns["Namespace: app"]
                            svc[Service]
                            pods[Nginx App Pods]
                            hpa[HPA  2-10 replicas]
                            svc --> pods
                            hpa -.scales.-> pods
                        end

                        subgraph mon_ns["Namespace: monitoring"]
                            prom[Prometheus]
                            graf[Grafana]
                        end

                        albctl[AWS Load Balancer Controller]
                    end
                end
            end
        end

        iam["IAM  —  IRSA / OIDC"]
    end

    internet --> alb
    igw --> alb
    alb --> svc
    nat --> internet
    priv -.egress.-> nat
    tf --> vpc
    tf --> eks
    tf --> iam
    iam --> albctl
    albctl --> alb
    eks -.scrapes.-> prom
```

## Prerequisites

| Tool | Version |
| --- | --- |
| AWS CLI | 2.15+ |
| Terraform | 1.6+ |
| kubectl | 1.29 compatible |
| Helm | 3.13+ |
| GitHub Actions | OIDC role with AWS permissions |

The AWS caller needs permissions to create VPC, EKS, IAM, EC2, ELB, S3, DynamoDB, and CloudWatch resources. For GitHub Actions, configure repository variable `AWS_ROLE_TO_ASSUME` with an IAM role trusted by GitHub OIDC.

For HTTPS ingress, create or import an ACM certificate in the cluster region for the host in `k8s/ingress/app-alb.yaml`. The AWS Load Balancer Controller can discover the certificate from the host name.

## Quick Start

1. Update `terraform/environments/dev/backend.hcl` with globally unique S3 bucket names.
2. Review `terraform/environments/dev/terraform.tfvars` and `k8s/ingress/app-alb.yaml` for region, AZs, owner, node sizing, and hostname.
3. Run `chmod +x scripts/*.sh && ./scripts/bootstrap.sh dev`.
4. Point `app.example.com` to the ALB DNS name shown by `kubectl get ingress -n app`.
5. Push an image tag such as `v1.0.0` to trigger `.github/workflows/deploy.yml`.

## Module Breakdown

| Module | Responsibility | Key resources |
| --- | --- | --- |
| `terraform/modules/vpc` | Network foundation across three AZs | VPC, public/private subnets, route tables, IGW, NAT |
| `terraform/modules/eks` | Kubernetes control plane and workers | EKS 1.29 cluster, managed node group, add-ons, OIDC provider |
| `terraform/modules/irsa` | Pod-level AWS identity | IAM policy, IAM role, OIDC trust policy |
| `terraform/modules/alb` | AWS Load Balancer Controller | Helm release, controller namespace, annotated service account |

## Environments

`dev` uses `t3.medium` nodes, two desired workers, and a single NAT gateway to keep cost low. `prod` uses larger node types, three desired workers, and one NAT gateway per AZ for better availability. Both environments share the same modules and differ only through `terraform.tfvars` and backend configuration.

## Autoscaling

The HPA in `k8s/hpa/app-hpa.yaml` targets 60% average CPU utilization with a minimum of 2 pods and maximum of 10 pods.

Example: each app pod requests `100m` CPU. With 2 replicas, total requested CPU is `200m`. If traffic drives average pod usage to `90m`, utilization is 90%, above the 60% target. Kubernetes calculates a higher replica count, scales out gradually, and then waits longer before scaling down to avoid flapping after a short traffic spike.

## Deployment

The application chart is in `helm/app-chart` and supports configurable image repository, tag, replicas, resources, service account annotations, probes, and Nginx content. Monitoring is installed from `kube-prometheus-stack` with overrides in `helm/monitoring/kube-prometheus-stack-values.yaml`.

Useful commands:

```bash
terraform -chdir=terraform init -backend-config=environments/dev/backend.hcl
terraform -chdir=terraform plan -var-file=environments/dev/terraform.tfvars
helm upgrade --install app-chart helm/app-chart --namespace app --create-namespace
helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  --values helm/monitoring/kube-prometheus-stack-values.yaml
```

## Cleanup

Run:

```bash
./scripts/destroy.sh dev
```

The destroy script removes Kubernetes ingress and Helm releases before Terraform destroys cloud infrastructure. This helps the AWS Load Balancer Controller clean up ALB resources before the VPC is deleted.

## Dev Cost Estimate

Approximate monthly cost for `us-east-1`, assuming 730 hours:

| Item | Quantity | Estimate |
| --- | ---: | ---: |
| EKS control plane | 1 | $73 |
| t3.medium worker nodes | 2 | $60 |
| NAT Gateway | 1 | $33 plus data processing |
| gp3 EBS for nodes | 80 GiB | $6 |
| ALB | 1 | $18 plus LCU usage |
| S3/DynamoDB state | Low usage | <$2 |
| CloudWatch logs | Depends on retention/traffic | $5-$20 |

Expected dev total: about `$190-$215/month` before data transfer and traffic-dependent load balancer or logging charges.

## Repository Layout

```text
eks-production-cluster/
├── terraform/
│   ├── modules/
│   │   ├── vpc/
│   │   ├── eks/
│   │   ├── alb/
│   │   └── irsa/
│   ├── environments/
│   │   ├── dev/
│   │   └── prod/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── helm/
│   ├── app-chart/
│   └── monitoring/
├── k8s/
│   ├── namespaces/
│   ├── hpa/
│   └── ingress/
├── .github/workflows/
├── scripts/
└── README.md
```

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

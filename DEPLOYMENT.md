# Deployment lab

## Local Docker
Build and run using README commands. Inspect with docker inspect; docker exec CONTAINER_ID id confirms non-root. Stop the container and observe graceful shutdown.

## Kubernetes (kind)
Install Docker, kind and kubectl. Build the Docker image as documented, then:
    kind create cluster --name java-learning
    bash scripts/kind-smoke.sh
    kubectl -n java-learning get pods,svc
    kubectl -n java-learning scale deployment/java-platform --replicas=3
    kubectl -n java-learning rollout status deployment/java-platform
    kubectl -n java-learning rollout restart deployment/java-platform
    kubectl -n java-learning rollout status deployment/java-platform

Observe readiness versus liveness, resource limits, deployment rollout and PodDisruptionBudget. Install a trusted compatible metrics-server in your local cluster before applying k8s/hpa.yaml; check kubectl top pods first. Metrics-server setup is not part of CI; HPA is a manifest exercise. Undo with kubectl rollout undo deployment/java-platform -n java-learning. Delete with kind delete cluster --name java-learning.

## AWS Terraform (optional, NOT applied automatically)
Terraform validate runs without AWS credentials:
    terraform -chdir=infra init -backend=false
    terraform -chdir=infra validate
    terraform -chdir=infra fmt

For deployment, use a disposable AWS sandbox, budget alerts, scoped temporary credentials, and existing private subnets with NAT or appropriate registry/log VPC endpoints. Do not put secrets or state in Git. Review the plan and estimated charges before applying. Set vpc_id, private_subnet_ids and image_uri in a local ignored tfvars file. Default desired_count=0. First create the ECR registry, authenticate Docker using AWS CLI, push a unique immutable image tag, provide the pushed image URI, and plan a desired_count of 1. This private service has no ingress; inspect task health and CloudWatch logs through the AWS console. A private ALB with restrictive security groups, TLS, application auth and network endpoints is a separate production exercise. Delete sandbox resources after learning; ECR images may need explicit deletion before destroying the registry. Avoid applying infrastructure to production or real customer accounts.

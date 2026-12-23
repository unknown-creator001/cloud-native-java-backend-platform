# Learning guide
1. Implement validation in PlatformService and inspect the tests. Explain why the same stateless operation can run on any replica.
2. Study the filter: request ID, sanitized metadata, MDC cleanup. Trace configuration from application.properties, environment and Kubernetes ConfigMap.
3. Compare the Maven build image and smaller JRE runtime. Explain numeric non-root UID, image layers and why no credentials belong in the image.
4. In kind, observe two replicas, port-forwarding, rollout, readiness, liveness, requests vs limits, PodDisruptionBudget and manual scale.
5. Configure metrics-server if practicing HPA. Explain HPA CPU utilization relative to requests, and why replicas cannot fix every bottleneck.
6. Read Terraform: provider, input, state, planned resource dependency, ECR, ECS Fargate task vs service, execution IAM role, private networking, log retention. Validate without applying. Sketch a private load balancer and least-privilege task role for future AWS API access.
7. Stretch: implement GitHub OIDC deploy with environment approval, image scanning/signature, remote encrypted state/locking, SLO alerts, canary release, infrastructure policy checks. No actual cloud deploy is claimed.
Exit criteria: build/test an image, explain probes and resource constraints, roll out and rollback local replicas, validate infrastructure and outline cost/credential safeguards.

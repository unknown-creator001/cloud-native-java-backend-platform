# Cloud-native Java backend platform

A stateless Spring Boot service with configuration, health probes, telemetry, a non-root container, Kubernetes deployment and Terraform-managed private AWS ECS infrastructure.

## Starter branch

Implement the TODOs before consulting the reference. Tests intentionally fail until complete.

## Learning workflow

Use **starter** to implement the commented TODOs independently. **main** is the full reference. Read LEARNING.md and practice each milestone before looking at the solution. The supplied tests compile in starter but intentionally fail until implementation.

Requirements: Java 17+, Maven 3.9 recommended, Git, terminal/IDE.

    git clone https://github.com/unknown-creator001/cloud-native-java-backend-platform.git
    cd cloud-native-java-backend-platform
    git switch starter
    git switch -c my-learning

    mvn verify
    mvn spring-boot:run
    curl http://localhost:8080/api/release

    docker build -t java-platform:local .
    docker run --rm -p 127.0.0.1:8080:8080 java-platform:local

See DEPLOYMENT.md for local Kubernetes and optional AWS exercises.

Use mvn verify to run the automated tests and create a build. GitHub Actions verifies main and compiles starter. Commit each completed milestone on your learning branch.

## Boundaries

A teaching platform, not production-ready infrastructure. AWS Terraform is intentionally not applied; cloud resources can incur charges. ECS has no public ingress and default desired count is zero. Local Kubernetes HPA requires metrics-server; no actual cloud credentials are included.

Educational use only, synthetic data only. Never deploy tutorial credentials or unauthenticated services to public networks.

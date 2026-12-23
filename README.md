# Cloud-native Java backend platform

A stateless Spring Boot service with configuration, health probes, telemetry, a non-root container, Kubernetes deployment and Terraform-managed private AWS ECS infrastructure.

**Using IntelliJ IDEA Community Edition?** [Jump to the local setup and run guide](#run-locally-in-intellij-idea-community-edition).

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

## Run locally in IntelliJ IDEA Community Edition

### 1. Open the project and choose a branch

1. Install **IntelliJ IDEA Community Edition**, Git, and a JDK (Java 17 is the tested baseline; use it for the most reproducible experience). In IntelliJ, select **File → Project Structure → Project**, choose a JDK, and set the language level to 17 (or SDK default if it is 17).
2. On the Welcome screen, choose **Get from VCS / Clone Repository** (or **File → New → Project from Version Control**). Paste `https://github.com/unknown-creator001/cloud-native-java-backend-platform.git`, select a local directory, and click **Clone**. If already cloned, open the checked-out folder instead.
3. Start on **main** to run the working example. Use the Git branch widget to select `main`, then pull the latest changes. When ready to solve it yourself, select `starter` (or use the Terminal: `git switch starter`), create your own branch with `git switch -c my-learning`, and keep your changes there. If you already have uncommitted work, commit or stash it before switching. TODO methods and failing behavior/tests on starter are intentional.
4. If IntelliJ has not imported the Maven project, choose **File → Open**, select the repository's root `pom.xml`, and open as a project. Alternatively, right-click `pom.xml` and select **Add as Maven Project** if shown. Wait for indexing and dependency downloads. In the **Maven** tool window, click **Reload All Maven Projects** if dependencies are red. Set Maven importer/runner JDK to Java 17 in **Settings/Preferences → Build, Execution, Deployment → Build Tools → Maven** if necessary. Use bundled Maven from the tool window or install Maven 3.9+ for the `mvn` terminal commands (`mvn -version`).

### 2. Run from IntelliJ

Use a standard **Application** run configuration, not a Spring Boot-specific configuration. Community Edition supports running the Java entry point and debugging it without an Ultimate license. Open the entry point listed below and click the green triangle next to `public static void main(String[] args)` → **Run**. For a reusable configuration, choose **Run → Edit Configurations → + → Application**, select the listed Main class, the Java 17 SDK, and the module containing that class. Set **Working directory** to the repository root (the folder containing this README). If fields are hidden, use **Modify options**. The **Program arguments** field is for application/CLI arguments, not VM options.

The Java app can run without Docker, Kubernetes or AWS. Docker is only needed for optional container exercises.

- Main class: `learning.platform.Application`
- Program arguments: leave blank
- Environment variables: leave blank unless specified below.
- Press **Run**. Wait for the Spring Boot startup message in the Run console. Keep the Run session open while you send requests.

### 3. Try the application

Use IntelliJ's **Terminal** for the following curl examples (macOS/Linux/Git Bash syntax) or reproduce the method, URL, headers and JSON body in Postman. On Windows PowerShell use `curl.exe` rather than the legacy `curl` alias; you may prefer Postman for JSON quoting. A browser works for simple GET endpoints only. No paid IntelliJ HTTP Client plugin is required.

```bash
curl -i http://localhost:8080/api/release
curl -i http://localhost:8080/actuator/health/readiness
curl -i -H 'Content-Type: application/json' -d '{"reference":"demo","units":2}' http://localhost:8080/api/validate
```

Expect environment=`local`, version=`local-dev`, readiness UP, and validation result ACCEPTABLE. Optionally edit the Application run config environment variables to `APP_RELEASE=intellij-demo` and `APP_ENVIRONMENT=dev`, restart and confirm that the response reflects the values.

For Docker or kind, **stop the local IntelliJ application** first to prevent port conflicts. Follow [DEPLOYMENT.md](DEPLOYMENT.md) for Docker builds, Kubernetes smoke tests and Terraform validation. No AWS account or paid infrastructure is required to run the Java app locally. Do not run Terraform apply unless you explicitly intend to provision sandbox resources and have reviewed cost/security.


### 4. Test and debug

- In the Project window, expand `src/test/java` (or the listed service modules' test folders). Right-click the test class or test method and choose **Run**. Alternatively open the Maven tool window and run the root **Lifecycle → test**, or run `mvn test` / `mvn verify` in IntelliJ's Terminal from the root.
- Click the gutter beside a line of business logic to place a breakpoint. Run the Application configuration using **Debug** (bug icon). Trigger the same console action or HTTP request; inspect variables, step over/into methods and resume. Use Run/Stop to terminate. Tests on main should pass with any stated infrastructure running; tests on starter intentionally fail until the TODOs are implemented.

### 5. Troubleshooting and cleanup

- **Red imports / unresolved dependencies:** check the JDK, reload Maven and let dependency downloads finish; run `mvn clean test` from the repository root if Maven is installed.
- **Unexpected TODO / UnsupportedOperationException:** verify the branch. To play with the complete app, run `main`; do not delete or overwrite your learning branch.
- **Port 8080 already in use:** stop the previous project's Run configuration (red square) and any old Compose stack. Run one repository at a time. For a single service you can also set Program arguments to `--server.port=8085` and change your request URLs; keep the documented ports for multi-service labs.
- **Connection refused:** wait for startup to complete and check IntelliJ's Run console for exceptions (the application must be running when you send HTTP requests).
- Close the Run session with the Stop button when finished. If you started the optional Docker container, stop it with Ctrl+C in its terminal; if you created the optional kind cluster, remove it as described in DEPLOYMENT.md. This service is for local development only.


See also [JetBrains: Run applications](https://www.jetbrains.com/help/idea/running-applications.html) and [Run configuration arguments and environment variables](https://www.jetbrains.com/help/idea/program-arguments-and-environment-variables.html).

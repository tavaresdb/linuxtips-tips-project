# AWS Infrastructure for GitHub Actions Runner and PostgreSQL
Terraform configuration to provision the AWS infrastructure required to run a self-hosted GitHub Actions runner and host a private Amazon RDS for PostgreSQL database.

The architecture provides secure connectivity between the runner and the database while allowing the runner to communicate with GitHub and required external services.

## Architecture
The architecture is organized around two main components:

- **EC2 Self-hosted Runner:** Executes GitHub Actions workflows and runs Liquibase migrations. See the [Database Migrations Repository](https://github.com/tavaresdb/github-actions-with-liquibase) for more details.
- **Amazon RDS for PostgreSQL:** Hosts the database targeted by the migrations.

![](img/architecture.png)

## Deployment
Infrastructure provisioning and lifecycle management are handled through the repository's GitHub Actions workflow.

The workflow is responsible for executing the Terraform deployment process and managing infrastructure changes according to the configured pipeline.

Review the workflow configuration and its required GitHub repository settings before triggering a deployment.

## License
This project is provided for learning and demonstration purposes.
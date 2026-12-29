# AWS Infrastructure for a GitHub Actions Runner and PostgreSQL
A proof of concept exploring the use of AWS infrastructure to support automated database migrations through a self-hosted GitHub Actions runner.

The architecture provides connectivity between the runner and a private PostgreSQL database, while allowing communication with GitHub and other required external services.

## Architecture
The architecture is organized around two main components:

- **EC2 Self-hosted Runner:** Executes GitHub Actions workflows and runs Liquibase migrations.
- **Amazon RDS for PostgreSQL:** Hosts the database targeted by the migrations.

![](img/architecture.png)

## Deployment
Infrastructure provisioning and lifecycle management are handled through the repository's GitHub Actions workflow.

The workflow is responsible for executing the Terraform deployment process and managing infrastructure changes according to the configured pipeline.

Review the workflow configuration and its required GitHub repository settings before triggering a deployment.

## Related Project
- [Liquibase Migrations Repository](https://github.com/tavaresdb/github-actions-with-liquibase)

The related repository contains the Liquibase changelogs and GitHub Actions workflow responsible for applying database schema changes.

> This repository is currently private.

## License
This project is provided for learning and demonstration purposes.

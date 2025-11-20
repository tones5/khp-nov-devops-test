## Overview

This repository contains a demo of a secure, developer-friendly CI/CD pipeline for deploying the sample application to **ECS Fargate**. Tech stack used in this demo:

* **Terraform + Terragrunt** (Infrastructure as Code) → [`/terraform`](./terraform)
* **GitHub Actions** (CI/CD pipelines) → [`/.github/workflows`](./.github/workflows)
* **Python** (security report generator) → [`/scripts`](./scripts)

---

## What’s Included in This Demo

### 1. Application CI/CD Pipeline

On every push to the `main` branch, GitHub Actions runs a complete pipeline.
The pipeline consists of four stages:

#### **Test**

* `unittest` - run unit tests
* `gitleaks` - detect secrets leakage
* `semgrep` - static code analysis
* `trivy` - container image scanning

#### **Build**

* Build and push the Docker image to **Amazon ECR**

#### **Deploy**

* Update the ECS task definition and service with the new application image

#### **Report**

* Generate security report

### 2. Infrastructure Pipeline

When changes are made in the `terraform/` directory, GitHub Actions automatically runs:

* `terragrunt plan`
* `terragrunt apply`

Infrastructure resources managed by this code include:

* ECS task definitions & services
* Load balancer routing rules
* Log group and security group

This approach improves DevEx by allowing developers to manage and deploy infrastructure changes alongside application changes.

### 3. Security Report Generator

A Python script is included to **aggregate and normalize outputs** from multiple security scanning tools.
Python is selected because it makes it easy to:

* Parse and merge multiple report formats
* Add test coverage to ensure correctness

### 4. Terraform + Terragrunt Structure

The demo includes only the Terraform modules relevant for review.
However, the code is structured to scale to multiple regions or multiple environments in the future using Terragrunt features such as DRY configuration, environment inheritance, and remote state management.

---

## Demo

* **Application Pipeline - Success**

![success](images/app_ci_success.png)

* **Application Pipeline - Failure**

![failure](images/app_ci_failure.png)

* **Sample Security Report**

![security](images/security_report.png)
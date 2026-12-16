# ⚡ CloudPulse — Multi-Environment Static Website CI/CD Pipeline

[![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS S3](https://img.shields.io/badge/AWS-S3%20Static%20Hosting-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com/s3/)
[![GitHub Actions](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](https://github.com/features/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-10B981?style=for-the-badge)](LICENSE)

An automated, production-grade **Multi-Environment CI/CD Pipeline** that builds, stamps, and deploys a responsive static SaaS web application (**CloudPulse**) across isolated **Development (`dev`)** and **Production (`prod`)** environments on **Amazon S3**, provisioned entirely via **Terraform Workspaces** and orchestrated by **GitHub Actions**.

---

## 📋 Table of Contents
- [Overview & Key Features](#-overview--key-features)
- [System Architecture](#-system-architecture)
- [Environment Isolation Matrix](#-environment-isolation-matrix)
- [Project Folder Structure](#-project-folder-structure)
- [Prerequisites](#-prerequisites)
- [Step-by-Step Setup Guide](#-step-by-step-setup-guide)
  - [1. Clone the Repository](#1-clone-the-repository)
  - [2. Create Least-Privilege AWS IAM User](#2-create-least-privilege-aws-iam-user)
  - [3. Provision Infrastructure with Terraform](#3-provision-infrastructure-with-terraform)
  - [4. Configure GitHub Secrets & Environments](#4-configure-github-secrets--environments)
  - [5. Trigger the CI/CD Pipeline](#5-trigger-the-cicd-pipeline)
- [Live Demo & Rollback Workflow](#-live-demo--rollback-workflow)
- [Cleanup / Teardown](#-cleanup--teardown)

---

## 🚀 Overview & Key Features

Manual website uploads are prone to human error, stale browser caches, and accidental overwrites in production. This repository solves those challenges with a fully automated DevOps workflow:

* **Multi-Environment Isolation (`dev` vs `prod`):** Uses **Terraform Workspaces** to provision completely separate S3 buckets and isolated state files from a single codebase.
* **Branch-Based Automated Routing:**
  * Pushing to `dev` automatically builds and deploys to the **Development** website.
  * Pushing/merging to `main` builds the release and pauses at a **Manual Approval Gate** before updating **Production**.
* **Dynamic Build Metadata Injection:** Automatically stamps the active environment (`DEVELOPMENT` / `PRODUCTION`), 7-character Git Commit SHA, and UTC deployment timestamp directly into the HTML during the build step.
* **Zero-Stale-Cache Sync:** Deploys with `aws s3 sync --delete --cache-control "no-cache, no-store, must-revalidate"` so deleted files are pruned and browsers always load the latest version immediately.
* **Least-Privilege Security:** S3 buckets enforce a **Read-Only Bucket Policy (`s3:GetObject`)** for public visitors, while the CI/CD IAM user is restricted strictly to `cloudpulse-site-*` buckets.

---

## 🏗️ System Architecture

```text
┌─────────────────────────────────────────────────────────────────────────┐
│                        Developer Local Machine                          │
│        git push origin dev              git push origin main            │
└─────────────────────────┬─────────────────────────────────┬─────────────┘
                          │                                 │
                          ▼                                 ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                      GitHub Repository & Actions                        │
│                                                                         │
│  [1. Build & Validate] ──► Verify frontend assets & stamp metadata      │
│                            ({{ENV}}, {{COMMIT_SHA}}, {{DEPLOY_TIME}})   │
│                                                                         │
│  [2. Branch Routing]                                                    │
│       ├── dev branch  ──► Auto-proceed to Dev Deployment                │
│       └── main branch ──► Pause at Prod Manual Approval Gate ⏸️         │
│                                                                         │
│  [3. Authenticate]    ──► Load encrypted AWS_ACCESS_KEY_ID & SECRET     │
│  [4. Atomic Sync]     ──► aws s3 sync dist/ s3://<bucket> --delete      │
└─────────────────────────┬─────────────────────────────────┬─────────────┘
                          │                                 │
                          ▼                                 ▼
┌──────────────────────────────────┐ ┌────────────────────────────────────┐
│     DEV S3 Static Website        │ │     PROD S3 Static Website         │
│  cloudpulse-site-dev-<hex>       │ │  cloudpulse-site-prod-<hex>        │
│  • Public Read-Only Policy       │ │  • Public Read-Only Policy         │
│  • Cache-Control: no-cache       │ │  • Cache-Control: no-cache         │
│  • Live Staging Endpoint (HTTP)  │ │  • Live Production Endpoint (HTTP) │
└──────────────────────────────────┘ └────────────────────────────────────┘
```
---
<img width="968" height="418" alt="image" src="https://github.com/user-attachments/assets/aa5dd5d2-09f2-4efe-bb44-50d6e01a7170" />

---

---

## 🔀 Environment Isolation Matrix

| Feature | Development (`dev`) | Production (`prod`) |
| :--- | :--- | :--- |
| **Git Branch** | `dev` | `main` |
| **Terraform Workspace** | `dev` | `prod` |
| **S3 Bucket Naming** | `cloudpulse-site-dev-<random-hex>` | `cloudpulse-site-prod-<random-hex>` |
| **Deployment Trigger** | Automatic on every push | Pull Request merge + **Manual Approval Gate** |
| **UI Ribbon Indicator** | Orange (`DEVELOPMENT`) | Blue/Green (`PRODUCTION`) |

---

## 📁 Project Folder Structure

```text
cloudpulse-cicd/
├── .github/
│   └── workflows/
│       └── deploy.yml          # Multi-environment GitHub Actions CI/CD pipeline
├── frontend/
│   ├── index.html              # Responsive SaaS landing page with build placeholders
│   ├── style.css               # Modern dark-mode UI styling
│   └── app.js                  # Interactive traffic estimator & pricing toggle
├── terraform/
│   ├── main.tf                 # S3 bucket, static website config & read-only policy
│   ├── variables.tf            # Configurable AWS region & project prefix
│   └── outputs.tf              # Exports bucket names & live HTTP website URLs
├── .gitignore                  # Ignores .terraform binaries, state files & OS clutter
└── README.md                   # Project documentation
```

---

## 🛠️ Prerequisites

Before setting up this project on your machine, ensure you have:
1. **An AWS Account** with permissions to create S3 buckets and IAM users.
2. **AWS CLI v2** installed and configured (`aws configure`).
3. **Terraform (`>= 1.5.0`)** installed locally.
4. **Git & a GitHub Account** to host the repository and run GitHub Actions.

---

## 📖 Step-by-Step Setup Guide

### 1. Clone the Repository

```bash
git clone https://github.com/nitinjaiswal02/cloudpulse-cicd.git
cd cloudpulse-cicd
```

---

### 2. Create Least-Privilege AWS IAM User

Create a dedicated IAM user (`github-actions-deployer`) with permissions restricted strictly to `cloudpulse-site-*` buckets:

```bash
# 1. Create the IAM user
aws iam create-user --user-name github-actions-deployer

# 2. Attach a scoped least-privilege S3 policy
aws iam put-user-policy \
  --user-name github-actions-deployer \
  --policy-name s3-deployer-policy \
  --policy-document '{
    "Version": "2012-10-17",
    "Statement": [
      {
        "Effect": "Allow",
        "Action": ["s3:PutObject", "s3:GetObject", "s3:DeleteObject"],
        "Resource": "arn:aws:s3:::cloudpulse-site-*/*"
      },
      {
        "Effect": "Allow",
        "Action": ["s3:ListBucket"],
        "Resource": "arn:aws:s3:::cloudpulse-site-*"
      }
    ]
  }'

# 3. Generate programmatic access keys (Save AccessKeyId & SecretAccessKey)
aws iam create-access-key --user-name github-actions-deployer
```

---

### 3. Provision Infrastructure with Terraform

Use **Terraform Workspaces** to provision both `dev` and `prod` S3 static website buckets:

```bash
cd terraform
terraform init

# 1. Provision Development Environment
terraform workspace new dev || terraform workspace select dev
terraform apply -auto-approve
terraform output   # Note down Dev s3_bucket_name & website_live_url

# 2. Provision Production Environment
terraform workspace new prod || terraform workspace select prod
terraform apply -auto-approve
terraform output   # Note down Prod s3_bucket_name & website_live_url
```

> **Tip:** You can view either environment's URL anytime by running:
> `terraform workspace select dev && terraform output website_live_url`

---

### 4. Configure GitHub Secrets & Environments

Go to your GitHub Repository $\rightarrow$ **Settings**:

#### A. Repository Secrets & Variables (`Settings → Secrets and variables → Actions`)
* **Secrets tab $\rightarrow$ New repository secret:**
  * `AWS_ACCESS_KEY_ID` = *(Your IAM user AccessKeyId)*
  * `AWS_SECRET_ACCESS_KEY` = *(Your IAM user SecretAccessKey)*
* **Variables tab $\rightarrow$ New repository variable:**
  * `AWS_REGION` = `ap-south-1` *(or your configured AWS region)*

#### B. GitHub Environments (`Settings → Environments`)
1. **`dev` Environment:**
   * Click **New environment** $\rightarrow$ Name it `dev` $\rightarrow$ **Configure environment**.
   * Under **Environment variables**, add `S3_BUCKET` = *(Your Dev `s3_bucket_name` from Terraform output)*.
2. **`prod` Environment:**
   * Click **New environment** $\rightarrow$ Name it `prod` $\rightarrow$ **Configure environment**.
   * Under **Deployment protection rules**, check **Required reviewers**, add your GitHub username, and click **Save protection rules**.
   * Under **Environment variables**, add `S3_BUCKET` = *(Your Prod `s3_bucket_name` from Terraform output)*.

---

### 5. Trigger the CI/CD Pipeline

Push your code to both `main` and `dev` branches:

```bash
cd ..
git push -u origin main

git checkout -b dev 2>/dev/null || git checkout dev
git merge main
git push -u origin dev
```

1. Open the **Actions** tab in your GitHub repository.
2. The **`dev`** workflow will automatically build and deploy to your **Dev URL**.
3. The **`main`** workflow will pause at the **Manual Approval Gate**—click **Review deployments $\rightarrow$ Select `prod` $\rightarrow$ Approve and deploy** to release to your **Prod URL**.

---

## 🔄 Live Demo & Rollback Workflow

### Promoting a New Feature (`dev` $\rightarrow$ `prod`)
```bash
# 1. Make a change on the dev branch and push
git checkout dev
# (Edit frontend/index.html, e.g., update v1.0.0 to v2.0.0)
git add .
git commit -m "feat: release v2.0.0"
git push origin dev

# 2. Verify changes on the Dev URL, then merge into main for Production
git checkout main
git merge dev
git push origin main
```

### Instant Production Rollback
If an issue is discovered after a production release, revert the commit on `main`:
```bash
git checkout main
git revert HEAD --no-edit
git push origin main
```
Approve the deployment in GitHub Actions, and Production will revert cleanly within seconds.

---

## 🧹 Cleanup / Teardown

To destroy all AWS resources created by this project and avoid any ongoing storage costs:

```bash
cd terraform

terraform workspace select dev
terraform destroy -auto-approve

terraform workspace select prod
terraform destroy -auto-approve
```

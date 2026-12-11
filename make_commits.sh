#!/bin/bash
# Run once from this folder: ./make_commits.sh git@github.com:OWNER/REPO.git
set -euo pipefail
[ -n "${1:-}" ] || { echo "usage: $0 <remote-url>"; exit 1; }
[ ! -d .git ] || { echo ".git already exists"; exit 1; }
git init -b main
c() { m=$1; shift; git add "$@"; git commit -m "$m"; }
c "chore: ignore secrets, state and dependencies" .gitignore
c "feat: add notes API with PostgreSQL schema" app/package.json app/package-lock.json app/app.js app/server.js app/schema.sql
c "test: cover health check and input validation" app/app.test.js
c "build: containerise app as non-root user" app/Dockerfile app/.dockerignore
c "feat: add compose stack and monitoring services" deploy/docker-compose.yml deploy/.env.example
c "feat: add scrape config, alert rules and Slack routing" deploy/monitoring
c "infra: add VPC, subnet and security group" terraform/main.tf terraform/variables.tf terraform/network.tf
c "infra: add private versioned artifact bucket" terraform/storage.tf
c "infra: add least-privilege instance and deploy roles" terraform/iam.tf
c "infra: add VM, static IP and cloud-init" terraform/compute.tf terraform/cloud-init.yaml terraform/outputs.tf
c "feat: add deploy and S3 demo scripts" scripts
c "ci: test, publish to S3 and deploy through SSM" .github
c "docs: add setup guide and AI declaration" README.md docs make_commits.sh
git remote add origin "$1"
git push -u origin main

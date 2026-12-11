# Notes service: Savannah Informatics DevOps take-home

| Task | Where |
|---|---|
| 1 App and database | `app/` |
| 2 Docker | `app/Dockerfile`, `deploy/docker-compose.yml` |
| 3 VM, static IP, Nginx | `terraform/compute.tf`, `terraform/cloud-init.yaml` |
| 4 Storage | `terraform/storage.tf`, `scripts/s3-demo.sh` |
| 5 IaC | `terraform/` |
| 6 CI/CD | `.github/workflows/deploy.yml` |
| 7 Monitoring | `deploy/monitoring/` |
| Bonus (KVM) | Not attempted |

## Run locally
    cd deploy && cp .env.example .env
    docker build -t notes-app:local ../app
    cp ../app/schema.sql .
    sudo mkdir -p /opt/app && echo https://example.invalid | sudo tee /opt/app/slack_url
    docker compose up -d db app
    curl localhost:3000/healthz

## Deploy
    cd terraform
    terraform init
    terraform apply -var ssh_cidr="$(curl -s https://checkip.amazonaws.com)/32" \
      -var ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)" -var github_repo=OWNER/REPO

In GitHub, add Actions variables `AWS_ROLE_ARN`, `ARTIFACT_BUCKET`, `INSTANCE_ID`
from the Terraform outputs. Wait for cloud-init (`cloud-init status --wait`), then run the workflow.

Grafana: `ssh -L 3001:localhost:3001 ubuntu@IP`, open http://localhost:3001
(password in `/opt/app/.env`), and import dashboard 1860.

Slack alerts need a real webhook in `/opt/app/slack_url`.

`terraform destroy` afterwards (empty the versioned bucket first). t3.small and the public IP cost money.

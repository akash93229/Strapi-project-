# Strapi + Terraform + Docker (Local + AWS)

> Minimal, ready-to-run repo to run Strapi locally (Docker Compose) and deploy to AWS EC2 using Terraform + user-data.

---

![Strapi](https://strapi.io/assets/images/strapi-logo.svg)

## Contents

* ✅ Quick Local Start (docker-compose)
* ✅ Deploy to AWS using Terraform (EC2 + user-data)
* ✅ Backup & Upgrade notes
* ✅ Troubleshooting & common fixes

---

## Quick Overview

This repo contains two working flows:

* `local-docker/` — run Strapi locally with `docker-compose up` (good for development).
* `terraform-aws/` — Terraform config that creates an EC2 instance and runs a user-data script to install Docker and start Strapi.

> **Tip:** Keep your project files in `local-docker/app` (this is the Strapi project folder used by the Docker image).

---

## Prerequisites

* Docker & Docker Compose installed (for local flow)
* Terraform (v1.5+ recommended)
* AWS account + IAM user with programmatic access and `ec2` permissions
* Your SSH public key available locally (e.g. `~/.ssh/id_rsa.pub`)
* (Optional) `aws` CLI configured: `aws configure`

---

## 1) Run locally (fastest)

Open a terminal in the `local-docker` folder and run:

```bash
cd local-docker
# bring containers up (detached)
docker-compose up -d

# check containers
docker ps

# inspect logs
docker-compose logs -f
```

Open the admin UI in your browser:

```
http://localhost:1337/admin
```

If you need to stop/remove:

```bash
docker-compose down
```

---

## 2) Deploy to AWS using Terraform (EC2)

> This flow provisions a single EC2 instance and runs a `user-data` script that installs Docker and starts Strapi. Use this for simple testing / small demos. For production, use RDS (Postgres), a managed blob store, and a proper reverse-proxy.

### 2.1 Prepare terraform variables

Copy the example variables file and edit values:

```bash
cd terraform-aws
cp terraform.tfvars.example terraform.tfvars
# Then open terraform.tfvars and set your values, e.g.:
# public_key_path = "~/.ssh/id_rsa.pub"
# allowed_ssh_cidr = "YOUR_IP/32"
# aws_region = "ap-south-1"
# ami = "ami-02b8269d5e85954ef"
# instance_type = "t2.medium"
```

Make sure `public_key_path` points to an existing public key file on the machine where you run `terraform`.

### 2.2 Initialize and apply

```bash
cd terraform-aws
terraform init
terraform apply -auto-approve
```

When apply finishes, Terraform prints the Strapi public URL. Example:

```
Outputs:
strapi_url = "http://<PUBLIC_IP>:1337/admin"
```

### 2.3 SSH & verify

SSH to the instance (example uses `ubuntu` user and `~/.ssh/id_rsa` private key):

```bash
ssh -i ~/.ssh/id_rsa ubuntu@<PUBLIC_IP>
```

Check docker & containers:

```bash
docker ps -a
docker logs -f <container-name>
curl http://localhost:1337
```

If the container is not running, you can start it manually (example):

```bash
# inside instance, cd to the folder where the app was created (see install-strapi.sh mount)
docker run -d --name strapi -p 1337:1337 -e STRAPI_HOST=0.0.0.0 -v $(pwd)/app:/srv/app strapi/strapi:latest
```

**Important:** ensure the EC2 security group has inbound rules for the port you use (80/1337/8080) from your IP or `0.0.0.0/0` depending on intended access.

---

## 3) Backup & restore (SQLite quick flow)

If you use the default local SQLite DB shipped inside the container, follow these steps to backup your data:

```bash
# copy SQLite DB from container to host
docker cp <container>:/srv/app/.tmp/data.db ./data-backup.db

# copy app files
sudo cp -r ./app ./app-backup
```

To restore into a new container:

```bash
docker cp ./data-backup.db <new-container>:/srv/app/.tmp/data.db
docker restart <new-container>
```

> Production note: prefer Postgres for production and use a proper DB dump (pg_dump / mysqldump).

---

## 4) Upgrade path (v3 → v4/v5)

* v3 → v5 is a major breaking upgrade. We **recommend** creating a fresh Strapi v5 project and migrating content.
* Steps: backup project & DB, run a fresh v5 container, import data (manual or scripted), migrate custom code to `src/api` structure.

---

## 5) Troubleshooting

### 5.1 Site unreachable / ERR_CONNECTION_REFUSED or TIMED_OUT

1. Verify container responds locally on the instance:

```bash
ssh ubuntu@<PUBLIC_IP>
curl http://localhost:1337
```

If that works, check security group inbound rules for the port (1337 or 8080 or 80).

2. Make sure Strapi listens on all interfaces:

```bash
docker run -d -e STRAPI_HOST=0.0.0.0 -p 1337:1337 strapi/strapi:latest
```

3. Check OS firewall (`ufw`) and ensure it allows the port.

### 5.2 Terraform errors: Invalid AMI or missing file

* If Terraform complains about `file(var.public_key_path)` make sure the path is correct and the file exists relative to where you run `terraform` (not the instance!).
* If AMI invalid, choose a valid AMI for your region (Ubuntu or Amazon Linux 2 recommended).

---

## 6) Recommended production improvements

* Use an **external managed DB** (Amazon RDS Postgres).
* Store uploads in **S3** and configure Strapi upload provider.
* Add a **reverse proxy** (Nginx) with HTTPS (Let’s Encrypt).
* Use ECS/EKS or a proper CI/CD pipeline for deployments.

---

## 7) File structure (quick)

```
strapi-terraform-docker-aws/
├─ local-docker/
│  ├─ app/                 # your Strapi project when you run locally
│  └─ docker-compose.yml
└─ terraform-aws/
   ├─ main.tf
   ├─ variables.tf
   ├─ outputs.tf
   ├─ install-strapi.sh    # user-data script executed on EC2 boot
   └─ terraform.tfvars.example
```

---

## 8) Want me to push a polished README to your repo?

I can:

* Edit and save this README in the repository (I can produce the file contents here), or
* Create a branch-ready ZIP you can upload, or
* Create a GitHub commit & push (I will need the remote repo details and authorization steps).

Tell me which option you prefer.

---

## License

MIT

---

*Made with ❤️ — instructions tailored for your repository layout.*

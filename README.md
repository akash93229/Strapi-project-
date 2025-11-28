# Strapi + Terraform + Docker (Local + AWS Free Tier)

This repository contains a minimal, **tested-ready** structure to:
- Run **Strapi locally** with Docker Compose.
- Deploy **Strapi to AWS EC2 (Free Tier)** using Terraform (EC2 + user_data installs Docker and runs Strapi).

**Important:** You must run the commands FROM the folders indicated below. `aws configure` is global.

---
## Project structure
```
strapi-terraform-docker-aws/
│── .gitignore
│── README.md
├── local-docker/
│   └── docker-compose.yml
└── terraform-aws/
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── install-strapi.sh
    └── terraform.tfvars.example
```

---
## 1) Run locally (fastest way to check Strapi works)
1. Install Docker Desktop (Windows) or Docker Engine & docker-compose.
2. Open terminal PowerShell/CMD/Git Bash.
3. Run:
```bash
cd local-docker
docker-compose up -d
```
4. Open browser: `http://localhost:1337/admin` and create admin user.

## 2) Deploy to AWS (Free Tier) using Terraform
**Pre-req (once):** create an IAM user with programmatic access and configure AWS CLI:
```powershell
aws configure
aws sts get-caller-identity
```
**Then (project folder commands):**
```powershell
cd terraform-aws
terraform init
terraform apply -auto-approve
```
After apply finishes, get the URL printed by Terraform:
```powershell
terraform output strapi_url
```
Open the URL in browser (example): `http://54.210.xx.xx:1337/admin`

### SSH into the instance (optional)
- This Terraform config registers your existing public key (see `terraform.tfvars.example` for `public_key_path`).
- To SSH (if your public key is `~/.ssh/id_rsa.pub`), run:
```bash
ssh -i ~/.ssh/id_rsa ec2-user@<public-ip>
```
Replace `~/.ssh/id_rsa` with your private key path.

### Cleanup (to avoid charges)
```powershell
cd terraform-aws
terraform destroy -auto-approve
```

## Files you should edit before apply (optional)
- `terraform-aws/terraform.tfvars.example` → copy to `terraform.tfvars` and update values:
  - `public_key_path` (defaults to `~/.ssh/id_rsa.pub`)
  - `allowed_ssh_cidr` (set to your IP e.g. `203.0.113.4/32` for safety)

## Troubleshooting tips
- If Terraform says invalid AMI, replace `ami` variable with an Amazon Linux 2 AMI for your region.
- If `user_data` fails to start Strapi, check EC2 instance System Log in AWS Console and `docker ps` via SSH.
- If Strapi is slow on `t2.micro`, it's expected: free tier instances have limited RAM (1GB).

---
## References (examples & docs)
- Official Strapi Docker docs: https://github.com/strapi/strapi-docker
- Example repo: Deploying Strapi on AWS (community): https://github.com/61FINTECH/deploy-strapi-on-aws
- Terraform + EC2 user_data examples and guides (search "Terraform EC2 user_data").

If you want, I can also push this to a GitHub repo for you (you give me the repo name), or produce a branch-ready ZIP you can upload directly.

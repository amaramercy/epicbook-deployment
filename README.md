# Deploy a Production-Ready Full-Stack Application on Azure with Terraform

A complete step-by-step guide to building multi-environment infrastructure with remote state, private networking, and enterprise security practices.

In this tutorial, you’ll deploy **Amah** — a full-stack application — across development and production environments on Azure (Australia East) using Terraform. By the end, you’ll have a working infrastructure that follows production best practices, including remote state management, private database access, and proper network segmentation.

## What You’ll Build

- Multi-environment infrastructure (dev and prod)
- Azure MySQL with private VNet access
- Ubuntu VMs with automated application deployment
- Remote state backend with locking in Azure Blob Storage
- Network Security Groups with least-privilege access

## Prerequisites

- Azure subscription
- Terraform >= 1.5.0 installed
- Azure CLI installed
- Basic understanding of Terraform and Azure

**Estimated time:** 2–3 hours  
**Estimated cost:** ~$30/month (dev) + ~$180/month (prod)

## Architecture Overview

We’ll deploy infrastructure in Australia East for both dev and prod, with different resource sizing:

| Environment | VNet        | VM  | MySQL   |
|-------------|------------|-----|---------|
| Development | 10.0.0.0/16 | B1s | B1ms    |
| Production  | 10.1.0.0/16 | B2s | D2ds_v4 |

Application VM hosts both frontend and backend.  
MySQL runs in a private subnet with no public access.

## Step 1: Set Up Remote State Backend

```bash
# Login to Azure
az login

# Create resource group for state storage
az group create --name tfstate-rg --location australiaeast

# Create storage account
az storage account create \
  --name tfstateamah \
  --resource-group tfstate-rg \
  --location australiaeast \
  --sku Standard_LRS \
  --encryption-services blob

# Create container for state files
az storage container create --name tfstate --account-name tfstateamah
Why: Azure Blob Storage provides state locking, preventing concurrent modifications that could corrupt your Terraform state.

Step 2: Project Structure
Recommended Terraform project structure:

css
Copy code
amah-terraform/
├── backend.tf
├── main.tf
├── variables.tf
├── terraform.tfvars
├── outputs.tf
├── modules/
│   ├── compute/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── cloud-init.yaml
│   ├── database/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── network/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
Tip: Keep terraform.tfvars out of version control for security.

Step 3: Build the Network Module
VNet, public and private subnets

NSGs with least-privilege access

Private subnet delegation for MySQL Flexible Server

(Details same as EpicBook example, replacing names with Amah)

Step 4: Build the Database Module
Azure MySQL Flexible Server in private subnet

Private DNS Zone linked to VNet

Explicit depends_on blocks to handle propagation

Step 5: Build the Compute Module
Ubuntu VM with cloud-init for automated deployment

Backend service running Node.js

Frontend React app served via Nginx

Retry logic to wait for MySQL availability

Step 6: Root Module Configuration
Resource Group per workspace

Modules: network, database, compute

Workspaces: dev and prod

Step 7: Deploy Development Environment
bash
Copy code
terraform init
terraform workspace new dev
terraform workspace select dev
terraform plan -out=dev.tfplan
terraform apply dev.tfplan
Verify deployment:

bash
Copy code
terraform output
curl http://$(terraform output -raw vm_public_ip)/gallery
Step 8: Deploy Production Environment
bash
Copy code
terraform workspace new prod
terraform workspace select prod
terraform plan -out=prod.tfplan
terraform apply prod.tfplan
Production gets larger VMs and higher-tier database SKU.

Step 9: Verify State Locking
Terraform workspaces + Azure Blob Storage prevent concurrent modifications.

Common Issues and Solutions
MySQL connection fails from VM: check private DNS and VNet link

Subnet delegation error: re-apply database module

Cloud-init fails: check /var/log/cloud-init-output.log

Clean Up Resources
bash
Copy code
terraform workspace select prod
terraform destroy
terraform workspace select dev
terraform destroy
terraform workspace delete dev
terraform workspace delete prod
Tip: Destroy prod when not in use to save cost.

Production Enhancements
High Availability: VM Scale Sets, MySQL replicas

Security: Azure Key Vault, Managed Identities

Operations: Azure Monitor, alerts, automated backups

CI/CD: GitHub Actions, Terratest

Conclusion
You now have production-grade multi-environment infrastructure on Azure Australia East. Key practices demonstrated:

Remote state management

Environment isolation via Terraform workspaces

Private networking for database security

Modular and reusable Terraform code
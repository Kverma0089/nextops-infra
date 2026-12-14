# NextOps Azure Infrastructure

Reusable Terraform configuration for Azure infrastructure automation across dev, QA, and prod environments. The project uses environment-specific variables and a separate remote state container for each environment.

## Purpose

- Create Azure resource groups consistently
- Provision virtual networks and subnets
- Deploy Linux virtual machines
- Configure public IP addresses and SSH network security rules
- Maintain isolated Terraform state for dev, QA, and prod

## Resources

- Resource groups
- Virtual networks
- Subnets
- Linux virtual machines
- Network security groups
- Public IP addresses
- Network interfaces

## Repository Structure

```text
environments/
  dev/
  qa/
  prod/
modules/
  azurerm_resource_group/
  azurerm_virtual_network/
  azurerm_subnet/
  azurerm_linux_virtual_machine/
```

## Remote State

The Terraform state uses Azure Storage:

- Storage account: `nextopsstg89`
- Resource group: `rg-nextops-infra`
- Dev container: `dev-tfstate`
- QA container: `qa-tfstate`
- Prod container: `prod-tfstate`

Before initializing Terraform, sign in to Azure and select the correct subscription:

```powershell
az login
az account set --subscription "<subscription-name-or-id>"
```

Confirm that the Azure identity can read and write blobs in `nextopsstg89`:

```powershell
az storage container list `
  --auth-mode login `
  --account-name nextopsstg89 `
  --query "[].name" `
  --output table
```

## VM Password

VM passwords are not stored in `terraform.tfvars`. Set the password through an environment variable before `terraform plan` or `terraform apply`.

```powershell
$env:TF_VAR_admin_passwords='{"vm-nextops-dev-01":"Use-A-Strong-Password"}'
```

Use a separate VM key for each environment when deploying QA or prod.

## SSH Access

The NSG allowlist uses a specific public IP with `/32` CIDR. If the source IP changes, update `admin_source_cidr` in the relevant environment `terraform.tfvars` file and apply Terraform again.

```powershell
curl.exe https://api.ipify.org
```

## Deploy an Environment

Run the Azure DevOps pipeline manually and select the target environment and action (`plan` or `apply`). The pipeline uses the Terraform extension tasks for formatting, initialization, validation, planning, and applying.

Before applying infrastructure:

1. Confirm the Azure service connection has access to the selected subscription and Terraform state storage.
2. Set the VM password using `TF_VAR_admin_passwords`.
3. Confirm `admin_source_cidr` contains the current trusted public IP.
4. Select `plan` first and review the generated Terraform plan.
5. Select `apply` only after reviewing the plan and confirming any required environment approvals.

Example dev password setup:

```powershell
$env:TF_VAR_admin_passwords='{"vm-nextops-dev-01":"Use-A-Strong-Password"}'
```

## Connect to the VM

```powershell
ssh nextopsadmin@<PUBLIC_IP>
```

## Security Notes

- Never commit passwords or access keys.
- Restrict SSH to known public IP addresses.
- Use Azure Blob Storage role permissions such as Storage Blob Data Contributor for the Terraform backend.
- Keep `.terraform/` and Terraform state files out of Git.
- Rotate VM passwords periodically and update deployments through an environment variable or secure pipeline secret.

## Azure DevOps Pipeline

The manual pipeline in [azure-pipelines.yml](azure-pipelines.yml) accepts:

- `environment`: `dev`, `qa`, or `prod`
- `action`: `plan` or `apply`
- `azureServiceConnection`: the Azure Resource Manager service connection name

The pipeline runs:

- Terraform formatting and validation
- Checkov
- Trivy
- KICS
- TFLint for linting
- Terraform init and plan
- Terraform apply from the saved plan

Before running the pipeline:

1. Install the Microsoft DevLabs Terraform extension in Azure DevOps.
2. Create an Azure Resource Manager service connection and provide its name using the `azureServiceConnection` pipeline parameter (default: `azure-nextops`).
3. Create Azure DevOps environments named `nextops-dev`, `nextops-qa`, and `nextops-prod`.
4. Optionally add approvals/checks to the Azure DevOps environment used for apply.
5. Store `TF_VAR_ADMIN_PASSWORDS` as a secret variable or environment variable group. The JSON value must use the VM name as the key.
6. Grant the service principal `Storage Blob Data Contributor` on `nextopsstg89` or an approved Azure backend role.

Example secret value:

```json
{"vm-nextops-dev-01":"Use-A-Strong-Password"}
```

Security scan results are published as build artifacts. Checkov findings, high/critical Trivy and KICS findings, and TFLint errors block the pipeline.

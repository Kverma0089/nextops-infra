# NextOps Azure Infrastructure

Terraform configuration to provision Azure infrastructure for dev, QA, and prod environments.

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

Run the following from one environment directory at a time.

```powershell
cd "C:\Terraform Batch18\nextops-infra\environments\dev"
terraform init -reconfigure
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Replace `dev` with `qa` or `prod` for the corresponding environment. Deploy and verify each environment in the order dev, QA, then prod.

## Connect to the VM

```powershell
ssh nextopsadmin@<PUBLIC_IP>
```

## Security Notes

- Never commit passwords or access keys.
- Restrict SSH to known public IP addresses.
- Use Azure Blob Storage role permissions such as Storage Blob Data Contributor for the Terraform backend.
- Keep `.terraform/` and Terraform state files out of Git.

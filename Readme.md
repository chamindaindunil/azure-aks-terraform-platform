# Azure AKS Terraform Platform

This repository provisions a shared Azure platform foundation for `dev`, `staging`, and `prod` environments using Terraform. Each environment has its own Terraform configuration and remote state key, and deploys the same set of platform modules.

## Platform resources

The environment configurations deploy:

- Virtual network, subnets, network security groups, and NSG rules
- Azure Kubernetes Service (AKS)
- Azure Container Registry (ACR)
- Azure PostgreSQL Flexible Server
- Azure Cache for Redis
- Azure Storage
- Azure Key Vault
- API Management
- Azure Front Door with WAF configuration

The reusable modules are under [`modules/`](modules). [`modules/azure-endpoint/`](modules/azure-endpoint) is present as an additional endpoint module but is not currently instantiated by an environment.

## Repository layout

```text
.
├── environments/
│   ├── dev/
│   ├── staging/
│   └── prod/
└── modules/
    ├── azure-apim/
    ├── azure-endpoint/
    ├── azure-frontdoor/
    ├── azure-k8s/
    ├── azure-keyvault/
    ├── azure-postgres/
    ├── azure-redis/
    ├── azure-registry/
    ├── azure-storage/
    └── azure-vnet/
```

Each environment contains provider, backend, module wiring, variables, and outputs.

## Prerequisites

- Terraform CLI
- Azure CLI
- An Azure subscription and tenant
- Permission to create the resources declared in the environment configuration
- Access to the shared Terraform state backend

The environment backends use:

| Setting | Value |
| --- | --- |
| Resource group | `tfstate-rg` |
| Storage account | `stellarhubtfstate` |
| Container | `tfstate` |
| Development state key | `dev/terraform.tfstate` |
| Staging state key | `stg/terraform.tfstate` |
| Production state key | `prod/terraform.tfstate` |

Create or otherwise provide the backend resources before running `terraform init`.

## Local setup

Authenticate to Azure and select the intended subscription:

```sh
az login
az account set --subscription "<subscription-id>"
```

Create a Terraform variable file from the supplied sample. The `dev` and `prod` environments provide `terraform.*.tfvars.sample`; staging currently contains `terraform.stg.tfvars`.

```sh
cp environments/dev/terraform.dev.tfvars.sample environments/dev/terraform.dev.tfvars
```

Repeat the copy-and-edit process for the environment you are using. For staging, the deploy workflow expects `environments/staging/terraform.stg.tfvars`; for production it expects `environments/prod/terraform.prod.tfvars`.

Update at least `subscription_id`, `tenant_id`, `environment`, and `location`, and review all resource-specific settings in the selected tfvars file. The environment names in the samples are `stellarhub-dev`, `stellarhub-stg`, and `stellarhub-prod`. Do not commit real tenant or subscription identifiers or other sensitive deployment values if they are not intended to be shared.

Initialize and inspect an environment:

```sh
cd environments/dev
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -var-file=terraform.dev.tfvars
```

Apply only when the plan is understood:

```sh
terraform apply -var-file=terraform.dev.tfvars
```

Run equivalent commands from `environments/staging` or `environments/prod`, using that environment's tfvars filename.

## GitHub Actions

### Validation

[`.github/workflows/terraform-ci.yml`](.github/workflows/terraform-ci.yml) runs for pull requests targeting `main` that change `environments/**`, `modules/**`, or the CI workflow.

It validates `dev`, `staging`, and `prod` with:

- `terraform fmt -check`
- `terraform init -backend=false`
- `terraform validate`
- TFLint
- Checkov

### Deployment

[`.github/workflows/terraform-deploy.yml`](.github/workflows/terraform-deploy.yml) runs on pushes to `main` that change `environments/**`, `modules/**`, or the deployment workflow.

The deployment matrix targets GitHub environments `dev`, `staging`, and `prod`, and uses these tfvars files:

| Environment | tfvars file |
| --- | --- |
| dev | `terraform.dev.tfvars` |
| staging | `terraform.stg.tfvars` |
| prod | `terraform.prod.tfvars` |

The workflow authenticates to Azure with GitHub OIDC using:

- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`

Configure these repository or environment secrets and an Azure workload identity/federated credential for each GitHub Environment subject. The Azure identity needs the required permissions for backend access and resource deployment. The deployment job also verifies that the environment tfvars file exists before planning.

Because the deploy workflow checks the working tree for each tfvars file and applies a saved plan, the required files must be available in the repository checkout before deployment. Do not store passwords or access keys in tfvars unless they are handled by an approved secrets mechanism.

## Outputs

The environments expose PostgreSQL and Redis connection details, storage endpoints and keys, AKS kubeconfig, Key Vault URI, Front Door custom-domain TXT records, API Management URLs, and ACR login details. Sensitive values are marked sensitive in Terraform and can be retrieved with `terraform output`.

For example:

```sh
terraform output
terraform output -raw postgreSQL_server_fqdn
terraform output -raw postgreSQL_admin_password
```

Be careful with sensitive output values and shell history.

## Useful checks

```sh
terraform fmt -check -no-color -recursive
terraform init -backend=false -input=false -no-color
terraform validate -no-color
```
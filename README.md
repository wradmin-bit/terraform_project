# Azure Proof-of-Concept Infrastructure (`terraform_project`)

Modular Terraform configuration and Jenkins CI/CD pipeline for provisioning an isolated Azure proof-of-concept network, compute tier, and restricted object storage environment.

## Architecture Overview

The `poc_network_compute` module provisions a segmented virtual network inside an existing Azure Resource Group (`terraform_project`):

- **Virtual Network & Subnets:**
  - Virtual Network (`vnet-dev-poc`, `10.0.0.0/16`)
  - **Public Subnet** (`snet-dev-public`, `10.0.1.0/24`) protected by `nsg-dev-public` (allows inbound HTTP on port `80`)
  - **Private Subnet** (`snet-dev-private`, `10.0.2.0/24`) protected by `nsg-dev-private` (allows inbound traffic from the public subnet and enables the `Microsoft.Storage` service endpoint)
- **Outbound & Inbound Routing:**
  - **NAT Gateway** (`nat-dev-private`) attached to a Standard Static Public IP (`pip-dev-nat`) for outbound internet access from the private subnet
  - **External Load Balancer** (`lb-dev-public`) with a Standard Static Public IP (`pip-dev-lb`), HTTP health probe (`port 80`), and load-balancing rule routing external HTTP traffic to the public VM backend pool
- **Compute Tier:**
  - **Public VM** (`vm-dev-public`): Ubuntu 24.04 LTS virtual machine in the public subnet behind the External Load Balancer
  - **Private VM** (`vm-dev-private`): Ubuntu 24.04 LTS virtual machine in the private subnet with no direct public IP
- **Assets Object Storage:**
  - **Storage Account** (`stpocassetswr2026dev`) with a private `assets` blob container and network rules configured with `default_action = "Deny"`, restricting access exclusively to `snet-dev-private` via VNet service endpoint

## Repository Structure

```text
terraform_project/
├── Jenkinsfile # Declarative CI/CD pipeline for init, validate, and plan
├── README.md # Project documentation and usage guide
├── modules/
│ └── poc_network_compute/
│ ├── main.tf # Core Azure network, load balancer, VM, and storage resources
│ ├── variables.tf # Reusable module input declarations
│ └── outputs.tf # Module output values (IDs, IPs, endpoints)
└── environments/
    └── dev/
        ├── main.tf # AzureRM provider configuration and module instantiation
        ├── variables.tf # Environment variable declarations
        ├── terraform.tfvars # Dev environment input values
        └── tfplan.txt # Generated Terraform execution plan artifact
```

## Module Inputs (`modules/poc_network_compute`)

| Name | Description | Type | Default |
| :--- | :--- | :--- | :--- |
| `environment` | Deployment environment prefix (e.g., `dev`) | `string` | — |
| `resource_group_name` | Name of the existing Azure Resource Group | `string` | — |
| `location` | Azure region for deployed resources | `string` | — |
| `vnet_address_space` | CIDR block for the Virtual Network | `list(string)` | `["10.0.0.0/16"]` |
| `public_subnet_prefix` | CIDR block for the public subnet | `list(string)` | `["10.0.1.0/24"]` |
| `private_subnet_prefix` | CIDR block for the private subnet | `list(string)` | `["10.0.2.0/24"]` |
| `vm_size` | Azure VM size for public and private instances | `string` | `"Standard_B1s"` |
| `admin_username` | Administrator username for Linux VMs | `string` | `"azureuser"` |
| `admin_ssh_public_key` | SSH public key for Linux VM authentication | `string` | — |
| `storage_account_name` | Globally unique lowercase alphanumeric Storage Account name | `string` | — |

## Usage

### Local Execution (`environments/dev`)

1. Authenticate to Azure using a Service Principal or Azure CLI:
   ```bash
   export ARM_CLIENT_ID="<client-id>"
   export ARM_CLIENT_SECRET="<client-secret>"
   export ARM_SUBSCRIPTION_ID="<subscription-id>"
   export ARM_TENANT_ID="<tenant-id>"
   ```
2. Initialize, validate, and generate the execution plan:
   ```bash
   cd environments/dev
   terraform init
   terraform validate
   terraform plan -no-color -out=tfplan.binary
   terraform show -no-color tfplan.binary > tfplan.txt
   ```

### CI/CD Pipeline (`Jenkinsfile`)

The root `Jenkinsfile` automates `terraform version`, `terraform init`, `terraform validate`, and `terraform plan` inside `environments/dev` using Jenkins global credentials (`AZURE_CLIENT_ID`, `AZURE_CLIENT_SECRET`, `AZURE_SUBSCRIPTION_ID`, and `AZURE_TENANT_ID`) and archives `environments/dev/tfplan.txt` as a build artifact.

# Lab 01: Deploying ARM Templates (PowerShell, CLI, Portal and Bicep)

**Dates:** 16-21 Dec 2026 | **Tools:** Azure Cloud Shell (PowerShell and Bash), Azure portal | **Source:** Microsoft Learn ARM template module

## Goal
Deploy the same ARM template to a resource group with Azure PowerShell, the Azure CLI and the Azure portal, then check each deployment.

## The template
One resource: a Log Analytics workspace (`Microsoft.OperationalInsights/workspaces`), with four parameters (`workspaceName`, `location`, `skuName`, `retentionInDays`) and a separate parameters file.

Files: [01-template.json](01-template.json) and [01-parameters.json](01-parameters.json)

I used a workspace because Azure Policy in my lab blocked storage accounts and managed disks (see Problems).

The lab resets between sessions and gives a new lab ID, so the screenshots show different lab numbers. I repeated the deployments on 20 and 21 Dec. The PowerShell, Bicep and deployments-list screenshots are from 21 Dec, and the CLI and portal screenshots are from 20 Dec.

## Method 1: Azure PowerShell
1. Created `template.json` and `parameters.json` in Cloud Shell.
2. Deployed:

```powershell
New-AzResourceGroupDeployment `
  -Name "ps-deploy-01" `
  -ResourceGroupName "LAB722" `
  -TemplateFile ~/template.json `
  -TemplateParameterFile ~/parameters.json `
  -Verbose
```

3. Result: `ProvisioningState: Succeeded`.

<img src="01-powershell-success.jpg" width="450" alt="PowerShell deployment succeeded">

## Method 2: Azure CLI
1. Deployed from Cloud Shell (Bash):

```bash
az deployment group create \
  --name cli-deploy-01 \
  --resource-group LAB722 \
  --template-file ~/law-template.json \
  --parameters ~/law-parameters.json \
  --verbose
```

2. Checked the result with `az deployment group show`. State: `Succeeded`.

<img src="02-cli-success.jpg" width="450" alt="CLI deployment succeeded">

## Method 3: Azure portal
1. Searched for **Deploy a custom template**, then **Build your own template in the editor**, and pasted the same JSON.
2. On **Basics** I chose resource group `LAB722`, region West US 3 and the parameter values.
3. On **Review + create**, validation passed, and I selected **Create**.

<img src="03-portal-review.jpg" width="450" alt="Portal review and create page">

4. Result: "Your deployment is complete".

<img src="04-portal-complete.jpg" width="450" alt="Portal deployment complete">

## Method 4: Azure Bicep
The lab's Bicep task deploys a managed disk, which my lab's policy blocks. So I changed the file to deploy the same Log Analytics workspace, and kept the file name `azuredeploydisk.bicep`.

Bicep file: [01-azuredeploydisk.bicep](01-azuredeploydisk.bicep)

1. Deployed it from Cloud Shell (Bash):

```bash
az deployment group create \
  --resource-group LAB722 \
  --template-file ~/azuredeploydisk.bicep
```

Without `--name`, Azure names the deployment after the file, so it appears as `azuredeploydisk`.

2. Checked the result:

```bash
az deployment group show \
  --resource-group LAB722 \
  --name azuredeploydisk \
  --query properties.provisioningState
```

It returned `"Succeeded"`, and `az resource list` showed the workspace as Succeeded.

<img src="08-bicep-success.jpg" width="450" alt="Bicep deployment succeeded">

## Checking all four
In the resource group, **Settings → Deployments** lists all four as Succeeded.

<img src="05-deployments-list.jpg" width="450" alt="Deployments list with azuredeploydisk, cli-deploy-01, ps-deploy-01 and the portal deployment">

| Method | Deployment name | Result |
|--------|-----------------|--------|
| PowerShell | `ps-deploy-01` | ✅ Succeeded |
| Azure CLI | `cli-deploy-01` | ✅ Succeeded |
| Portal | `CustomDeployment-…` | ✅ Succeeded |
| Bicep | `azuredeploydisk` | ✅ Succeeded |
| Export template (portal) | n/a | ⚠️ Completed with errors, so I deployed a trimmed template |
## Problems and fixes
**1. Blocked by Azure Policy (`RequestDisallowedByPolicy`).**
I reused a parameters file from an earlier lab session, so the workspace name contained the old lab ID (`lab722-<old-id>-logs`). The deployment was blocked, and the portal blocked it the same way. When I changed the name to contain the current lab's ID, it succeeded. I think the lab policy only allows names with the current lab ID, but I haven't read the policy definition to confirm it.

<img src="06-name-blocked.jpg" width="450" alt="Deployment blocked by policy, then fixed with the correct name">

**2. The exported template was too big.**
Exporting the workspace gave `ExportTemplateCompletedWithErrors` and a template with 740 resources. Deploying it failed policy validation on child resources. I fixed it by deploying only the single workspace resource.

<img src="07-export-errors.jpg" width="450" alt="Export template completed with errors">

**3. Earlier attempts (15-16 Dec).**
A blank template deployed successfully with PowerShell. Adding a storage account was blocked by policy three times, with different names and security settings. Managed disks were blocked too.

**4. Typing mistakes.**
Pasting two commands on one line caused a `ParserError`, and pasting a piece of JSON into the prompt caused another. Fix: write each file with its own command and run one command per line.

## What I learned
- The same template works with PowerShell, the CLI and the portal. Only the way I run it changes.
- A parameters file keeps values like names out of the template.
- Giving each deployment its own `-Name` makes the deployment history easy to read.
- Azure Policy can block a deployment even when the template is valid, so reading the error matters.
- Exporting a template can produce much more than needed. Trim it to what I need.
- Bicep is a shorter way to write the same template, and `az deployment group create` deploys it in the same way.

## Takeaway
Next time I'll open the policy definition named in the error to see which rule blocked my deployment.

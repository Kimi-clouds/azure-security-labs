# Lab 01: Deploy an ARM Template with Azure PowerShell

**Dates:** 15-16 Dec 2026 | **Tool:** Azure Cloud Shell (PowerShell) | **Source:** Microsoft Learn ARM template exercise

## Goal
Create an Azure Resource Manager (ARM) template, deploy it to a resource group from Cloud Shell, and check the deployment history.

## Steps
1. Opened Azure Cloud Shell (PowerShell) and listed the available regions with `Get-AzLocation`.
2. Set the resource group: `$rg = "LAB722"`
3. Created `azuredeploy.json` with the blank template structure.
4. Deployed it with `New-AzResourceGroupDeployment`, using a dated deployment name (`blanktemplate-12-16-2026`).
5. Checked the result with `Get-AzResourceGroupDeployment`. It showed `Succeeded`.
6. Wrote a template with a storage account (`Microsoft.Storage/storageAccounts`) and tried to deploy it.

## What I learned
- An ARM template is a JSON file with fixed sections, and the `resources` section is where the actual resources go.
- A blank template still deploys successfully, with no resources created.
- Deployments are kept in the resource group's deployment history.
- Deployment mode was `Incremental`.

## Problems and fixes
- **ParserError:** I pasted two PowerShell commands on one line. Fix: run each command on its own line.
- **Storage account blocked by Azure Policy (three tries):**
  1. 15 Dec, different lab: unique storage name, `supportsHttpsTrafficOnly: true`. Blocked with `RequestDisallowedByPolicy`.
  2. 15 Dec, same lab: added `minimumTlsVersion: TLS1_2` and `allowBlobPublicAccess: false`. Blocked again.
  3. 16 Dec, LAB722: new random unique name. Blocked again.
  
  So the lab's policy blocked the deployment whatever the name or security settings. The error didn't show me the exact rule, so this step stays unfinished.

## Screenshots

**Resource group (LAB722)**

<img src="01-resource-group.jpg" width="450" alt="Resource group LAB722">

**ParserError (two commands on one line)**

<img src="02-parser-error.jpg" width="450" alt="ParserError in Cloud Shell">

**Blank template deployed: Succeeded**

<img src="03-deployment-succeeded.jpg" width="450" alt="Deployment succeeded and deployment history">

**Storage account template (15 Dec)**

<img src="05-storage-template.jpg" width="450" alt="Storage account template in Cloud Shell">

**Blocked again with security settings added (15 Dec)**

<img src="06-hardened-attempt.jpg" width="450" alt="Storage deployment blocked after adding TLS and public access settings">

**Blocked by Azure Policy in LAB722 (16 Dec)**

<img src="04-policy-block.jpg" width="450" alt="Storage deployment blocked by policy in LAB722">

## Takeaway
Azure Policy can block a deployment even when the template is valid. In a real job I'd read the policy definition named in the error to see which rule was violated.

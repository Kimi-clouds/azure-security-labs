param workspaceName string = 'lab722-68377865-logs'
param location string = resourceGroup().location
param skuName string = 'PerGB2018'
param retentionInDays int = 30

resource logWorkspace 'Microsoft.OperationalInsights/workspaces@2022-10-01' = {
  name: workspaceName
  location: location
  properties: {
    sku: {
      name: skuName
    }
    retentionInDays: retentionInDays
  }
}

output workspaceId string = logWorkspace.id

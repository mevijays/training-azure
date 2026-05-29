param baseName string

@allowed(['dev', 'stage', 'prod'])
param env string

param location string
param tags object

param webResourceId string
param apiResourceId string
param storageResourceId string

resource law 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'law-${baseName}-${env}'
  location: location
  tags: tags
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: env == 'prod' ? 90 : 30
  }
}

resource appi 'Microsoft.Insights/components@2020-02-02' = {
  name: 'appi-${baseName}-${env}'
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: law.id
  }
}

// Diagnostic settings — wire app + storage to the workspace
resource diagWeb 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: any(webResourceId)
  name: 'diag-web'
  properties: {
    workspaceId: law.id
    logs: [
      { categoryGroup: 'allLogs', enabled: true }
    ]
    metrics: [
      { category: 'AllMetrics', enabled: true }
    ]
  }
}

resource diagApi 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: any(apiResourceId)
  name: 'diag-api'
  properties: {
    workspaceId: law.id
    logs: [
      { categoryGroup: 'allLogs', enabled: true }
    ]
    metrics: [
      { category: 'AllMetrics', enabled: true }
    ]
  }
}

output workspaceId string = law.id
output appInsightsConnectionString string = appi.properties.ConnectionString

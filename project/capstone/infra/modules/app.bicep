param baseName string

@allowed(['dev', 'stage', 'prod'])
param env string

param location string

@description('Subnet ID for App Service VNet integration (the api subnet)')
param apiVnetIntegrationSubnetId string

param dbFqdn string
param storageAccountName string
param tags object

var planSku = env == 'prod' ? 'P1v3' : 'B1'

resource plan 'Microsoft.Web/serverfarms@2024-04-01' = {
  name: 'plan-${baseName}-${env}'
  location: location
  tags: tags
  sku: {
    name: planSku
    tier: planSku == 'B1' ? 'Basic' : 'PremiumV3'
  }
  kind: 'linux'
  properties: { reserved: true }
}

resource web 'Microsoft.Web/sites@2024-04-01' = {
  name: 'web-${baseName}-${env}-${substring(uniqueString(resourceGroup().id), 0, 6)}'
  location: location
  tags: tags
  kind: 'app,linux'
  identity: { type: 'SystemAssigned' }
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'NODE|20-lts'
      alwaysOn: env == 'prod'
      appSettings: [
        { name: 'WEBSITES_PORT', value: '3000' }
        { name: 'API_URL', value: 'https://api-${baseName}-${env}.azurewebsites.net' }
      ]
    }
  }
}

resource webStaging 'Microsoft.Web/sites/slots@2024-04-01' = if (env != 'dev') {
  parent: web
  name: 'staging'
  location: location
  tags: tags
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
  }
}

resource api 'Microsoft.Web/sites@2024-04-01' = {
  name: 'api-${baseName}-${env}-${substring(uniqueString(resourceGroup().id), 0, 6)}'
  location: location
  tags: tags
  kind: 'app,linux'
  identity: { type: 'SystemAssigned' }
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    virtualNetworkSubnetId: apiVnetIntegrationSubnetId
    siteConfig: {
      linuxFxVersion: 'NODE|20-lts'
      alwaysOn: env == 'prod'
      appSettings: [
        { name: 'WEBSITES_PORT', value: '3000' }
        { name: 'DB_HOST', value: dbFqdn }
        { name: 'DB_NAME', value: 'bluleaf' }
        { name: 'STORAGE_ACCOUNT', value: storageAccountName }
        // DB_PASS is mounted from KV reference (set manually or via pipeline)
      ]
    }
  }
}

output webResourceId string = web.id
output webName       string = web.name
output webHostname   string = web.properties.defaultHostName

output apiResourceId string = api.id
output apiName       string = api.name
output apiHostname   string = api.properties.defaultHostName

output webPrincipalId string = web.identity.principalId
output apiPrincipalId string = api.identity.principalId

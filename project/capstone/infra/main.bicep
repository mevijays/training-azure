// BlueLeaf Bookstore — root deployment
// Targets: a single resource group (created beforehand: `az group create`).
// Wires all modules together. Outputs the public Front Door URL.

targetScope = 'resourceGroup'

@allowed(['dev', 'stage', 'prod'])
param env string = 'dev'

@description('Azure region for all resources')
param location string = resourceGroup().location

@description('Base name used for all resources')
param baseName string = 'blueleaf'

@description('Common tags applied to every resource')
param tags object = {
  project: 'blueleaf'
  env: env
  owner: 'platform-team'
  managed_by: 'bicep'
  cost_center: '1042'
}

@secure()
@description('PostgreSQL admin password — pass in from KV / pipeline variable')
param dbAdminPassword string

// =====================
// Networking
// =====================
module net 'modules/network.bicep' = {
  name: 'network'
  params: {
    baseName: baseName
    env: env
    location: location
    tags: tags
  }
}

// =====================
// Data
// =====================
module data 'modules/data.bicep' = {
  name: 'data'
  params: {
    baseName: baseName
    env: env
    location: location
    subnetId: net.outputs.dbSubnetId
    privateDnsZoneId: net.outputs.privatePgDnsZoneId
    dbAdminPassword: dbAdminPassword
    tags: tags
  }
}

// =====================
// App tier
// =====================
module app 'modules/app.bicep' = {
  name: 'app'
  params: {
    baseName: baseName
    env: env
    location: location
    apiVnetIntegrationSubnetId: net.outputs.apiSubnetId
    dbFqdn: data.outputs.pgFqdn
    storageAccountName: data.outputs.imagesAccountName
    tags: tags
  }
}

// =====================
// Front Door / WAF
// =====================
module fd 'modules/frontdoor.bicep' = {
  name: 'frontdoor'
  params: {
    baseName: baseName
    env: env
    tags: tags
    webHostname: app.outputs.webHostname
    apiHostname: app.outputs.apiHostname
  }
}

// =====================
// Observability
// =====================
module obs 'modules/observability.bicep' = {
  name: 'observability'
  params: {
    baseName: baseName
    env: env
    location: location
    tags: tags
    // Wire diagnostic settings to resources we created
    webResourceId: app.outputs.webResourceId
    apiResourceId: app.outputs.apiResourceId
    storageResourceId: data.outputs.imagesAccountId
  }
}

// =====================
// Outputs
// =====================
output frontDoorUrl string = fd.outputs.url
output webAppName string = app.outputs.webName
output apiAppName string = app.outputs.apiName
output dbHost string = data.outputs.pgFqdn
output keyVaultName string = data.outputs.keyVaultName

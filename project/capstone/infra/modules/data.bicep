param baseName string

@allowed(['dev', 'stage', 'prod'])
param env string

param location string
param subnetId string
param privateDnsZoneId string

@secure()
param dbAdminPassword string

param tags object

// =====================
// Storage account for book images
// =====================
resource storage 'Microsoft.Storage/storageAccounts@2024-01-01' = {
  name: 'st${baseName}${env}${uniqueString(resourceGroup().id)}' // ≤24 chars, lowercase
  location: location
  tags: tags
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    publicNetworkAccess: 'Disabled'
  }
}

resource storageBlobSvc 'Microsoft.Storage/storageAccounts/blobServices@2024-01-01' = {
  parent: storage
  name: 'default'
  properties: {
    deleteRetentionPolicy: { enabled: true, days: 7 }
    containerDeleteRetentionPolicy: { enabled: true, days: 7 }
    isVersioningEnabled: true
  }
}

resource imagesContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2024-01-01' = {
  parent: storageBlobSvc
  name: 'book-images'
  properties: {
    publicAccess: 'None'
  }
}

// =====================
// Key Vault
// =====================
resource kv 'Microsoft.KeyVault/vaults@2024-04-01-preview' = {
  name: 'kv-${baseName}-${env}-${substring(uniqueString(resourceGroup().id), 0, 6)}'
  location: location
  tags: tags
  properties: {
    tenantId: subscription().tenantId
    sku: { family: 'A', name: 'standard' }
    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
    publicNetworkAccess: 'Enabled' // for the lab; tighten in prod
  }
}

resource dbPasswordSecret 'Microsoft.KeyVault/vaults/secrets@2024-04-01-preview' = {
  parent: kv
  name: 'db-password'
  properties: {
    value: dbAdminPassword
  }
}

// =====================
// PostgreSQL Flexible Server
// =====================
var sku = env == 'prod' ? 'Standard_B2ms' : 'Standard_B1ms'
var ha = env == 'prod'

resource pg 'Microsoft.DBforPostgreSQL/flexibleServers@2024-08-01' = {
  name: 'pg-${baseName}-${env}-${substring(uniqueString(resourceGroup().id), 0, 6)}'
  location: location
  tags: tags
  sku: {
    name: sku
    tier: 'Burstable'
  }
  properties: {
    version: '16'
    administratorLogin: 'bluleafadmin'
    administratorLoginPassword: dbAdminPassword
    storage: { storageSizeGB: 32 }
    network: {
      delegatedSubnetResourceId: subnetId
      privateDnsZoneArmResourceId: privateDnsZoneId
    }
    highAvailability: ha ? { mode: 'ZoneRedundant' } : { mode: 'Disabled' }
    backup: {
      backupRetentionDays: env == 'prod' ? 30 : 7
      geoRedundantBackup: env == 'prod' ? 'Enabled' : 'Disabled'
    }
  }
}

output imagesAccountId   string = storage.id
output imagesAccountName string = storage.name
output keyVaultName      string = kv.name
output pgFqdn            string = pg.properties.fullyQualifiedDomainName

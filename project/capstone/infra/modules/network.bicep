@description('Base name')
param baseName string

@allowed(['dev', 'stage', 'prod'])
param env string

param location string
param tags object

var vnetAddressSpace = env == 'prod' ? '10.30.0.0/16' : (env == 'stage' ? '10.20.0.0/16' : '10.10.0.0/16')

resource vnet 'Microsoft.Network/virtualNetworks@2024-01-01' = {
  name: 'vnet-${baseName}-${env}'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [vnetAddressSpace]
    }
    subnets: [
      {
        name: 'web'
        properties: {
          addressPrefix: cidrSubnet(vnetAddressSpace, 24, 0)
        }
      }
      {
        name: 'api'
        properties: {
          addressPrefix: cidrSubnet(vnetAddressSpace, 24, 1)
          delegations: [
            {
              name: 'appservice-delegation'
              properties: {
                serviceName: 'Microsoft.Web/serverfarms'
              }
            }
          ]
        }
      }
      {
        name: 'db'
        properties: {
          addressPrefix: cidrSubnet(vnetAddressSpace, 24, 2)
          delegations: [
            {
              name: 'pg-delegation'
              properties: {
                serviceName: 'Microsoft.DBforPostgreSQL/flexibleServers'
              }
            }
          ]
        }
      }
    ]
  }
}

// Private DNS zone for PostgreSQL flexible server
resource pgDns 'Microsoft.Network/privateDnsZones@2024-06-01' = {
  name: '${baseName}-${env}.postgres.database.azure.com'
  location: 'global'
  tags: tags
}

resource pgDnsLink 'Microsoft.Network/privateDnsZones/virtualNetworkLinks@2024-06-01' = {
  name: 'link-vnet'
  parent: pgDns
  location: 'global'
  properties: {
    registrationEnabled: false
    virtualNetwork: { id: vnet.id }
  }
}

output vnetId string = vnet.id
output webSubnetId string = '${vnet.id}/subnets/web'
output apiSubnetId string = '${vnet.id}/subnets/api'
output dbSubnetId  string = '${vnet.id}/subnets/db'
output privatePgDnsZoneId string = pgDns.id

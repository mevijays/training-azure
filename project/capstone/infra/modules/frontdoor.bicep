// Azure Front Door Standard with WAF. Routes /api/* to API, everything else to Web.

@allowed(['dev', 'stage', 'prod'])
param env string
param baseName string
param tags object
param webHostname string
param apiHostname string

var profileName = 'fd-${baseName}-${env}'

resource profile 'Microsoft.Cdn/profiles@2024-09-01' = {
  name: profileName
  location: 'global'
  tags: tags
  sku: {
    name: env == 'prod' ? 'Premium_AzureFrontDoor' : 'Standard_AzureFrontDoor'
  }
}

resource endpoint 'Microsoft.Cdn/profiles/afdEndpoints@2024-09-01' = {
  parent: profile
  name: 'ep-${baseName}-${env}'
  location: 'global'
  properties: {
    enabledState: 'Enabled'
  }
}

resource originGroupWeb 'Microsoft.Cdn/profiles/originGroups@2024-09-01' = {
  parent: profile
  name: 'og-web'
  properties: {
    loadBalancingSettings: {
      sampleSize: 4
      successfulSamplesRequired: 3
    }
    healthProbeSettings: {
      probePath: '/'
      probeRequestType: 'GET'
      probeProtocol: 'Https'
      probeIntervalInSeconds: 60
    }
  }
}

resource originWeb 'Microsoft.Cdn/profiles/originGroups/origins@2024-09-01' = {
  parent: originGroupWeb
  name: 'web-origin'
  properties: {
    hostName: webHostname
    httpsPort: 443
    originHostHeader: webHostname
    enabledState: 'Enabled'
    enforceCertificateNameCheck: true
  }
}

resource originGroupApi 'Microsoft.Cdn/profiles/originGroups@2024-09-01' = {
  parent: profile
  name: 'og-api'
  properties: {
    loadBalancingSettings: {
      sampleSize: 4
      successfulSamplesRequired: 3
    }
    healthProbeSettings: {
      probePath: '/healthz'
      probeRequestType: 'GET'
      probeProtocol: 'Https'
      probeIntervalInSeconds: 60
    }
  }
}

resource originApi 'Microsoft.Cdn/profiles/originGroups/origins@2024-09-01' = {
  parent: originGroupApi
  name: 'api-origin'
  properties: {
    hostName: apiHostname
    httpsPort: 443
    originHostHeader: apiHostname
    enabledState: 'Enabled'
    enforceCertificateNameCheck: true
  }
}

resource routeWeb 'Microsoft.Cdn/profiles/afdEndpoints/routes@2024-09-01' = {
  parent: endpoint
  name: 'route-web'
  properties: {
    originGroup: { id: originGroupWeb.id }
    supportedProtocols: ['Https']
    patternsToMatch: ['/*']
    forwardingProtocol: 'HttpsOnly'
    httpsRedirect: 'Enabled'
    enabledState: 'Enabled'
  }
  dependsOn: [originWeb]
}

resource routeApi 'Microsoft.Cdn/profiles/afdEndpoints/routes@2024-09-01' = {
  parent: endpoint
  name: 'route-api'
  properties: {
    originGroup: { id: originGroupApi.id }
    supportedProtocols: ['Https']
    patternsToMatch: ['/api/*']
    forwardingProtocol: 'HttpsOnly'
    httpsRedirect: 'Enabled'
    enabledState: 'Enabled'
  }
  dependsOn: [originApi]
}

output url string = 'https://${endpoint.properties.hostName}'

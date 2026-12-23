param suffix string
param track string

var tags = { 'azd-env-name': suffix }

resource app 'Microsoft.Web/sites@2023-12-01' existing = {
  name: 'app-asw-${suffix}'
}

resource workspace 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'log-asw-${suffix}'
  location: resourceGroup().location
  tags: tags
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 30
  }
}

resource insights 'Microsoft.Insights/components@2020-02-02' = {
  name: 'appi-asw-${suffix}'
  location: resourceGroup().location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: workspace.id
  }
}

resource currentSettings 'Microsoft.Web/sites/config@2022-09-01' existing = {
  parent: app
  name: 'appsettings'
}

// .NET uses the in-code distro; the other tracks use the Linux autoinstrumentation agent.
module settings 'appsettings.bicep' = {
  name: '${deployment().name}-appsettings'
  params: {
    suffix: suffix
    current: currentSettings.list().properties
    additions: union({
      APPLICATIONINSIGHTS_CONNECTION_STRING: insights.properties.ConnectionString
    }, track == 'dotnet' ? {} : {
      ApplicationInsightsAgent_EXTENSION_VERSION: '~3'
    })
  }
}

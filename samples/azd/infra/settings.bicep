param suffix string
param blob bool

resource app 'Microsoft.Web/sites@2023-12-01' existing = {
  name: 'app-asw-${suffix}'
}
resource insights 'Microsoft.Insights/components@2020-02-02' existing = {
  name: 'appi-asw-${suffix}'
}
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: 'stasw${suffix}'
}
resource blobs 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' existing = {
  parent: storage
  name: 'default'
}
resource container 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' existing = {
  parent: blobs
  name: 'workshop'
}

var reader = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '2a2b9908-6ea1-4ae2-8e65-a410df84e7d1')
resource readBlob 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (blob) {
  name: guid(container.id, app.id, reader)
  scope: container
  properties: {
    principalId: app.identity.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: reader
  }
}

resource currentSettings 'Microsoft.Web/sites/config@2022-09-01' existing = {
  parent: app
  name: 'appsettings'
}

// App settings use a replace operation. Merge in Azure; never export their values.
module settings 'appsettings.bicep' = {
  name: '${deployment().name}-appsettings'
  params: {
    suffix: suffix
    current: currentSettings.list().properties
    additions: blob ? {
      BLOB_SERVICE_URL: storage.properties.primaryEndpoints.blob
    } : {
      APPLICATIONINSIGHTS_CONNECTION_STRING: insights.properties.ConnectionString
    }
  }
}

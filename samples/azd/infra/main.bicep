targetScope = 'subscription'

@minLength(6)
@maxLength(10)
param environmentName string
param location string
@allowed(['dotnet', 'python', 'java', 'node'])
param track string
@allowed(['hosting', 'telemetry', 'blob', 'github'])
param task string
param repository string = ''

resource group 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-asw-${environmentName}'
  location: location
  tags: { 'azd-env-name': environmentName }
}

// Later tasks must not redeploy the F1 plan or replace the running site's configuration.
module hosting 'hosting.bicep' = if (task == 'hosting') {
  name: 'hosting-${environmentName}'
  scope: group
  params: {
    suffix: environmentName
    track: track
  }
}

module telemetry 'telemetry.bicep' = if (task == 'telemetry') {
  name: 'telemetry-${environmentName}'
  scope: group
  params: {
    suffix: environmentName
    track: track
  }
}

module settings 'settings.bicep' = if (task == 'blob') {
  name: 'blob-${environmentName}'
  scope: group
  params: {
    suffix: environmentName
  }
}

module github 'github.bicep' = if (task == 'github') {
  name: 'github-${environmentName}'
  scope: group
  params: {
    suffix: environmentName
    repository: repository
  }
}

resource app 'Microsoft.Web/sites@2023-12-01' existing = {
  scope: group
  name: 'app-asw-${environmentName}'
}
output AZURE_RESOURCE_GROUP string = group.name
output AZURE_WEBAPP_NAME string = app.name
output API_URL string = task == 'hosting' ? hosting!.outputs.apiUrl : 'https://${app.properties.defaultHostName}'

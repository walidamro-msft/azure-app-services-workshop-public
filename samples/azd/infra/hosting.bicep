param suffix string
param track string

var runtimes = {
  dotnet: 'DOTNETCORE|11.0'
  python: 'PYTHON|3.13'
  java: 'JAVA|21-java21'
  node: 'NODE|24-lts'
}
var tags = { 'azd-env-name': suffix }

resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: 'asp-asw-${suffix}'
  location: resourceGroup().location
  tags: tags
  kind: 'linux'
  sku: {
    name: 'F1'
    tier: 'Free'
  }
  properties: { reserved: true }
}

resource app 'Microsoft.Web/sites@2023-12-01' = {
  name: 'app-asw-${suffix}'
  location: resourceGroup().location
  tags: union(tags, { 'azd-service-name': 'api' })
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: runtimes[track]
      alwaysOn: false
      ftpsState: 'Disabled'
      appCommandLine: track == 'python' ? 'gunicorn --bind=0.0.0.0:8000 --workers=1 --threads=4 --timeout=120 app:app' : ''
      appSettings: [
        { name: 'WORKSHOP_STAGE', value: 'production' }
        { name: 'SCM_DO_BUILD_DURING_DEPLOYMENT', value: contains(['python', 'node'], track) ? 'true' : 'false' }
      ]
    }
  }
}

resource sticky 'Microsoft.Web/sites/config@2022-09-01' = {
  parent: app
  name: 'slotConfigNames'
  properties: {
    appSettingNames: ['WORKSHOP_STAGE', 'BLOB_SERVICE_URL']
  }
}

output apiUrl string = 'https://${app.properties.defaultHostName}'

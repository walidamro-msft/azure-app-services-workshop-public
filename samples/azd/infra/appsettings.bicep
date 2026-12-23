param suffix string
@secure()
param current object
@secure()
param additions object

resource app 'Microsoft.Web/sites@2023-12-01' existing = {
  name: 'app-asw-${suffix}'
}

// The parent module reads the current settings; writing them here avoids a self-dependency.
resource settings 'Microsoft.Web/sites/config@2022-09-01' = {
  parent: app
  name: 'appsettings'
  properties: union(current, additions)
}

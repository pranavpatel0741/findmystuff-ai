// FindMyStuff AI on Azure: what is set up once and kept (deploy/azure/setup.sh).
// The apps that change with every release are in apps.bicep.
//
// Sized for the lowest cost: PostgreSQL B1ms with 32 GB (free for 12 months
// on Azure for Students), a Standard registry (free there too), a Container
// Apps environment on its Consumption profile and Blob Storage for photos.
// Azure for Students allows only a few regions (setup.sh checks); the web app
// runs as a small container because Static Web Apps is offered in none of
// them.

@description('Short name every resource starts with.')
param prefix string = 'findmystuff'

param location string = resourceGroup().location

@description('The GitHub repository allowed to deploy, as owner/name.')
param githubRepo string = 'pranavpatel0741/findmystuff-ai'

@description('How GitHub starts the token subject for this repository. Repositories using immutable subjects add ids (repo:owner@id/name@id); setup.sh reads it from GitHub.')
param githubSubjectPrefix string = 'repo:${githubRepo}'

@description('PostgreSQL administrator password. Kept in Key Vault by setup.sh.')
@secure()
param dbPassword string

@description('Lets setup.sh write the secrets: the signed-in user\'s object id.')
param adminObjectId string

var unique = uniqueString(resourceGroup().id)
var dbUser = 'findmystuff'

resource logs 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: '${prefix}-logs'
  location: location
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 30
    // Well under the 5 GB a month that is free.
    workspaceCapping: { dailyQuotaGb: json('0.15') }
  }
}

resource env 'Microsoft.App/managedEnvironments@2026-07-01' = {
  name: '${prefix}-env'
  location: location
  properties: {
    // Named outright: with no mode, Azure now makes an express environment,
    // which runs no jobs (the migrations) and reads no Key Vault secrets.
    // Only the Consumption profile: billed per second of use, with none of
    // the hourly charge that dedicated profiles bring.
    environmentMode: 'WorkloadProfiles'
    workloadProfiles: [{ name: 'Consumption', workloadProfileType: 'Consumption' }]
    appLogsConfiguration: {
      destination: 'log-analytics'
      logAnalyticsConfiguration: {
        customerId: logs.properties.customerId
        sharedKey: logs.listKeys().primarySharedKey
      }
    }
  }
}

resource registry 'Microsoft.ContainerRegistry/registries@2023-07-01' = {
  // checkov:skip=CKV_AZURE_139: closing public access needs the Premium tier; there is no admin user and only the deploy identity can push
  // checkov:skip=CKV_AZURE_166: image quarantine needs the Premium tier; images are built and pushed only by the release workflow
  name: '${prefix}${unique}'
  location: location
  sku: { name: 'Standard' }
  properties: { adminUserEnabled: false }
}

resource vault 'Microsoft.KeyVault/vaults@2023-07-01' = {
  // checkov:skip=CKV_AZURE_109: Container Apps on the Consumption plan reach the vault over its public endpoint; access is by role only, for two managed identities
  // checkov:skip=CKV_AZURE_189: as above: no virtual network on the Consumption plan, and no access policies or keys
  // checkov:skip=CKV_AZURE_110: purge protection can never be turned off and would block re-creating this demo's vault; soft delete keeps deleted secrets for 7 days
  // checkov:skip=CKV_AZURE_42: soft delete is on; purge protection is left off, as above
  name: '${prefix}-${take(unique, 8)}'
  location: location
  properties: {
    tenantId: subscription().tenantId
    sku: { family: 'A', name: 'standard' }
    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 7
  }
}

resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  // checkov:skip=CKV_AZURE_206: North Central US has no availability zones, and the photos are kept at most 30 days after release; locally redundant fits the student budget
  // checkov:skip=CKV_AZURE_35: no virtual network on the Consumption plan; shared keys are off, so only identities with a role can read private blobs or write
  // checkov:skip=CKV_AZURE_43: the name is computed: the prefix and uniqueString, lowercase, at most 24 characters
  name: take('${prefix}${unique}', 24)
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    // Blurred photos are public; sharp ones are not (private container).
    allowBlobPublicAccess: true
    // Only the app's identity writes: no account keys.
    allowSharedKeyAccess: false
  }
}

resource blobs 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storage
  name: 'default'
  properties: {
    deleteRetentionPolicy: { enabled: true, days: 7 }
    containerDeleteRetentionPolicy: { enabled: true, days: 7 }
    // The web app draws blurred photos itself, fetching them with CORS:
    // without this rule the browser refuses them. Read only, and the public
    // container is public anyway.
    cors: {
      corsRules: [
        {
          allowedOrigins: ['*']
          allowedMethods: ['GET', 'HEAD']
          allowedHeaders: ['*']
          exposedHeaders: ['*']
          maxAgeInSeconds: 3600
        }
      ]
    }
  }
}

resource publicPhotos 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  // checkov:skip=CKV_AZURE_34: public by design: it holds only blurred photos with their metadata stripped; sharp ones are in the private container
  parent: blobs
  name: 'public'
  properties: { publicAccess: 'Blob' }
}

resource privatePhotos 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobs
  name: 'private'
  properties: { publicAccess: 'None' }
}

resource db 'Microsoft.DBforPostgreSQL/flexibleServers@2024-08-01' = {
  name: '${prefix}-db-${take(unique, 6)}'
  location: location
  sku: { name: 'Standard_B1ms', tier: 'Burstable' }
  properties: {
    version: '16'
    administratorLogin: dbUser
    administratorLoginPassword: dbPassword
    storage: { storageSizeGB: 32, autoGrow: 'Disabled' }
    backup: { backupRetentionDays: 7, geoRedundantBackup: 'Disabled' }
    highAvailability: { mode: 'Disabled' }
    network: { publicNetworkAccess: 'Enabled' }
  }
}

resource database 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2024-08-01' = {
  parent: db
  name: 'findmystuff'
}

// Reachable from Azure services only (0.0.0.0 is Azure's rule for that), over
// TLS, with the password from Key Vault.
resource fromAzure 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2024-08-01' = {
  parent: db
  name: 'AllowAzureServices'
  properties: { startIpAddress: '0.0.0.0', endIpAddress: '0.0.0.0' }
}

// The apps sign in as this identity: pull images, read secrets, store photos.
resource appIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-app'
  location: location
}

// GitHub Actions deploys as this identity, with no stored password.
resource deployIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${prefix}-deploy'
  location: location
}

resource githubMain 'Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials@2023-01-31' = {
  parent: deployIdentity
  name: 'github-main'
  properties: {
    issuer: 'https://token.actions.githubusercontent.com'
    subject: '${githubSubjectPrefix}:ref:refs/heads/main'
    audiences: ['api://AzureADTokenExchange']
  }
}

var roles = {
  acrPull: '7f951dda-4ed3-4680-a7ca-43fe172d538d'
  acrPush: '8311e382-0749-4cb8-b61a-304f252e45ec'
  blobContributor: 'ba92f5b4-2d11-453d-a403-e96b0029c9fe'
  secretsUser: '4633458b-17de-408a-b874-0445c86b69e6' // gitleaks:allow (Azure's built-in role id)
  secretsOfficer: 'b86a8fe4-44ce-4948-aee5-eccb2c155cd7' // gitleaks:allow (Azure's built-in role id)
  contributor: 'b24988ac-6180-42a0-ab88-20f7382dd24c'
}

resource appPulls 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: registry
  name: guid(registry.id, appIdentity.id, roles.acrPull)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.acrPull)
    principalId: appIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource appStoresPhotos 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: storage
  name: guid(storage.id, appIdentity.id, roles.blobContributor)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.blobContributor)
    principalId: appIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource appReadsSecrets 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: vault
  name: guid(vault.id, appIdentity.id, roles.secretsUser)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.secretsUser)
    principalId: appIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource adminWritesSecrets 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: vault
  name: guid(vault.id, adminObjectId, roles.secretsOfficer)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.secretsOfficer)
    principalId: adminObjectId
    principalType: 'User'
  }
}

resource deployPushes 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: registry
  name: guid(registry.id, deployIdentity.id, roles.acrPush)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.acrPush)
    principalId: deployIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

resource deployUpdates 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(resourceGroup().id, deployIdentity.id, roles.contributor)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roles.contributor)
    principalId: deployIdentity.properties.principalId
    principalType: 'ServicePrincipal'
  }
}

output registry string = registry.name
output registryServer string = registry.properties.loginServer
output vault string = vault.name
output storageAccount string = storage.name
output dbHost string = db.properties.fullyQualifiedDomainName
output dbServer string = db.name
output envName string = env.name
output deployClientId string = deployIdentity.properties.clientId

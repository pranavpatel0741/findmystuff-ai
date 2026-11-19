// FindMyStuff AI on Azure: the apps, deployed with every release by
// .github/workflows/deploy-azure.yml. The resources they use (core.bicep)
// already exist. Secrets are read from Key Vault by the apps' identity;
// none pass through this template or GitHub.
//
// Zero downtime: each app runs one revision at a time, and a new revision
// takes traffic only once its probes pass; the old one serves until then.

param prefix string = 'findmystuff'
param location string = resourceGroup().location

@description('Image tag to run: the git commit.')
param tag string

@description('Run the database migrations job only; the apps stay as they are.')
param migrateOnly bool = false

@description('API replicas. Above 1, the API is serverless and a worker runs the background jobs.')
@minValue(1)
@maxValue(3)
param apiReplicas int = 1

@description('Accounts are made ahead of time: no sign-up or password reset.')
param signUpOpen bool = false

var unique = uniqueString(resourceGroup().id)
var scaledOut = apiReplicas > 1

resource env 'Microsoft.App/managedEnvironments@2024-03-01' existing = {
  name: '${prefix}-env'
}
resource registry 'Microsoft.ContainerRegistry/registries@2023-07-01' existing = {
  name: '${prefix}${unique}'
}
resource vault 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: '${prefix}-${take(unique, 8)}'
}
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: take('${prefix}${unique}', 24)
}
resource db 'Microsoft.DBforPostgreSQL/flexibleServers@2024-08-01' existing = {
  name: '${prefix}-db-${take(unique, 6)}'
}
resource web 'Microsoft.Web/staticSites@2023-12-01' existing = {
  name: '${prefix}-web'
}
resource appIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: '${prefix}-app'
}

var apiName = '${prefix}-api'
var agentsName = '${prefix}-agents'
var redisName = '${prefix}-redis'
var apiHost = '${apiName}.${env.properties.defaultDomain}'
var agentsHost = '${agentsName}.${env.properties.defaultDomain}'
var webUrl = 'https://${web.properties.defaultHostname}'
var serverImage = '${registry.properties.loginServer}/server:${tag}'

var registries = [
  { server: registry.properties.loginServer, identity: appIdentity.id }
]
var identity = {
  type: 'UserAssigned'
  userAssignedIdentities: { '${appIdentity.id}': {} }
}

// Each Key Vault secret the server reads, by its Serverpod password name.
var serverSecrets = {
  database: 'db-password'
  redis: 'redis-password'
  serviceSecret: 'service-secret'
  emailSecretHashPepper: 'email-pepper'
  jwtHmacSha512PrivateKey: 'jwt-private'
  jwtRefreshTokenHashPepper: 'jwt-pepper'
  serverSideSessionKeyHashPepper: 'session-pepper'
  geminiApiKey: 'gemini-key'
  adminEmails: 'admin-emails'
  desks: 'desks'
  demoAccounts: 'demo-accounts'
}
var secrets = [
  for s in items(serverSecrets): {
    name: s.value
    keyVaultUrl: '${vault.properties.vaultUri}secrets/${s.value}'
    identity: appIdentity.id
  }
]
var serverEnv = concat(
  [
    { name: 'SERVERPOD_RUN_MODE', value: 'production' }
    { name: 'SERVERPOD_LOGGING_MODE', value: 'normal' }
    { name: 'SERVERPOD_API_SERVER_PUBLIC_HOST', value: apiHost }
    { name: 'SERVERPOD_DATABASE_HOST', value: db.properties.fullyQualifiedDomainName }
    { name: 'SERVERPOD_DATABASE_NAME', value: 'findmystuff' }
    { name: 'SERVERPOD_DATABASE_USER', value: 'findmystuff' }
    { name: 'SERVERPOD_DATABASE_REQUIRE_SSL', value: 'true' }
    { name: 'SERVERPOD_REDIS_ENABLED', value: 'true' }
    { name: 'SERVERPOD_REDIS_HOST', value: redisName }
    { name: 'SERVERPOD_REDIS_PORT', value: '6379' }
    { name: 'SERVERPOD_PASSWORD_signUpOpen', value: signUpOpen ? 'true' : 'false' }
    { name: 'AZURE_STORAGE_ACCOUNT', value: storage.name }
    { name: 'AZURE_CLIENT_ID', value: appIdentity.properties.clientId }
  ],
  [
    for s in items(serverSecrets): {
      name: 'SERVERPOD_PASSWORD_${s.key}'
      secretRef: s.value
    }
  ]
)
var small = { cpu: json('0.25'), memory: '0.5Gi' }
var probes = [
  {
    type: 'Startup'
    httpGet: { path: '/', port: 8080 }
    periodSeconds: 5
    failureThreshold: 36
  }
  {
    type: 'Readiness'
    httpGet: { path: '/', port: 8080 }
    periodSeconds: 10
    failureThreshold: 3
  }
  {
    type: 'Liveness'
    httpGet: { path: '/', port: 8080 }
    periodSeconds: 30
    failureThreshold: 3
  }
]

// Migrations, run before each release; only additive ones, so the running
// revision keeps working (deploy/README.md).
resource migrate 'Microsoft.App/jobs@2024-03-01' = {
  name: '${prefix}-migrate'
  location: location
  identity: identity
  properties: {
    environmentId: env.id
    configuration: {
      triggerType: 'Manual'
      replicaTimeout: 900
      replicaRetryLimit: 0
      manualTriggerConfig: { parallelism: 1, replicaCompletionCount: 1 }
      registries: registries
      secrets: secrets
    }
    template: {
      containers: [
        {
          name: 'migrate'
          image: serverImage
          resources: small
          env: concat(serverEnv, [
            { name: 'SERVERPOD_SERVER_ROLE', value: 'maintenance' }
            { name: 'SERVERPOD_APPLY_MIGRATIONS', value: 'true' }
          ])
        }
      ]
    }
  }
}

// Redis: live notices between servers, and caches. Nothing is kept on disk;
// it is reached only inside the environment.
resource redis 'Microsoft.App/containerApps@2024-03-01' = if (!migrateOnly) {
  name: redisName
  location: location
  identity: identity
  properties: {
    environmentId: env.id
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: false
        transport: 'tcp'
        targetPort: 6379
        exposedPort: 6379
      }
      registries: registries
      secrets: filter(secrets, s => s.name == 'redis-password')
    }
    template: {
      containers: [
        {
          name: 'redis'
          image: '${registry.properties.loginServer}/redis:7-alpine'
          resources: small
          command: ['/bin/sh', '-c']
          args: [
            'exec redis-server --requirepass "$REDIS_PASSWORD" --save "" --appendonly no --maxmemory 200mb --maxmemory-policy allkeys-lru'
          ]
          env: [{ name: 'REDIS_PASSWORD', secretRef: 'redis-password' }]
        }
      ]
      scale: { minReplicas: 1, maxReplicas: 1 }
    }
  }
}

resource api 'Microsoft.App/containerApps@2024-03-01' = if (!migrateOnly) {
  name: apiName
  location: location
  identity: identity
  properties: {
    environmentId: env.id
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 8080
        transport: 'auto'
        allowInsecure: false
      }
      registries: registries
      secrets: secrets
    }
    template: {
      containers: [
        {
          name: 'api'
          image: serverImage
          resources: small
          env: concat(serverEnv, [
            {
              name: 'SERVERPOD_SERVER_ROLE'
              value: scaledOut ? 'serverless' : 'monolith'
            }
          ])
          probes: probes
        }
      ]
      scale: {
        minReplicas: 1
        maxReplicas: apiReplicas
        rules: [
          { name: 'busy', http: { metadata: { concurrentRequests: '50' } } }
        ]
      }
    }
  }
  dependsOn: [redis]
}

// Scaled out: one server that runs the background jobs (photo analysis,
// re-matching, retention), unreachable from outside.
resource worker 'Microsoft.App/containerApps@2024-03-01' = if (!migrateOnly && scaledOut) {
  name: '${prefix}-worker'
  location: location
  identity: identity
  properties: {
    environmentId: env.id
    configuration: {
      activeRevisionsMode: 'Single'
      registries: registries
      secrets: secrets
    }
    template: {
      containers: [
        {
          name: 'worker'
          image: serverImage
          resources: small
          env: concat(serverEnv, [
            { name: 'SERVERPOD_SERVER_ROLE', value: 'monolith' }
          ])
          probes: probes
        }
      ]
      scale: { minReplicas: 1, maxReplicas: 1 }
    }
  }
  dependsOn: [redis]
}

// The assistants: MCP for staff, A2A for students. Asleep when unused.
resource agents 'Microsoft.App/containerApps@2024-03-01' = if (!migrateOnly) {
  name: agentsName
  location: location
  identity: identity
  properties: {
    environmentId: env.id
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 8095
        transport: 'auto'
        allowInsecure: false
      }
      registries: registries
    }
    template: {
      containers: [
        {
          name: 'agents'
          image: '${registry.properties.loginServer}/agents:${tag}'
          resources: small
          env: [
            { name: 'FINDMYSTUFF_URL', value: 'https://${apiHost}/' }
            { name: 'FINDMYSTUFF_APP_URL', value: '${webUrl}/' }
            { name: 'AGENTS_PUBLIC_URL', value: 'https://${agentsHost}' }
            { name: 'AGENTS_ALLOWED_ORIGINS', value: webUrl }
          ]
          probes: [
            {
              type: 'Readiness'
              httpGet: { path: '/health', port: 8095 }
              periodSeconds: 10
            }
          ]
        }
      ]
      scale: { minReplicas: 0, maxReplicas: 1 }
    }
  }
}

output apiUrl string = 'https://${apiHost}/'
output agentsUrl string = 'https://${agentsHost}'
output webUrl string = webUrl
output web string = web.name
output migrateJob string = migrate.name

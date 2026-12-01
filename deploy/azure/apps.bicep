// FindMyStuff AI on Azure: the apps, deployed with every release by
// .github/workflows/deploy-azure.yml. The resources they use (core.bicep)
// already exist. Secrets are read from Key Vault by the apps' identity;
// none pass through this template or GitHub.
//
// Zero downtime: each app runs one revision at a time, and a new revision
// takes traffic only once its probes pass; the old one serves until then.
// The apps: API, Redis, the assistants, the web app, and the migrations job.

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

// Inside the private network (core.bicep).
resource env 'Microsoft.App/managedEnvironments@2024-03-01' existing = {
  name: '${prefix}-vnet-env'
}
resource registry 'Microsoft.ContainerRegistry/registries@2023-07-01' existing = {
  name: '${prefix}${unique}'
}
// The vault's address from its name: it must be known as the deployment
// starts.
var vaultUri = 'https://${prefix}-${take(unique, 8)}${environment().suffixes.keyvaultDns}/'
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: take('${prefix}${unique}', 24)
}
resource db 'Microsoft.DBforPostgreSQL/flexibleServers@2024-08-01' existing = {
  name: '${prefix}-pg-${take(unique, 6)}'
}
resource appIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: '${prefix}-app'
}

var apiName = '${prefix}-api'
var agentsName = '${prefix}-agents'
var redisName = '${prefix}-redis'
var webName = '${prefix}-web'
var apiHost = '${apiName}.${env.properties.defaultDomain}'
var agentsHost = '${agentsName}.${env.properties.defaultDomain}'
var webUrl = 'https://${webName}.${env.properties.defaultDomain}'
var serverImage = '${registry.properties.loginServer}/server:${tag}'

var registries = [
  { server: registry.properties.loginServer, identity: appIdentity.id }
]
var identity = {
  type: 'UserAssigned'
  userAssignedIdentities: { '${appIdentity.id}': {} }
}

// Each Key Vault secret the server reads, by its Serverpod password name.
// The apps sign in to the database with their own login, which can read
// and write rows but not change tables; only the migrations job has the
// administrator's password.
var appLogin = { user: 'findmystuff_app', secret: 'db-app-password' } // checkov:skip=CKV_SECRET_6: a secret's name in Key Vault, not its value
var adminLogin = { user: 'findmystuff', secret: 'db-password' } // checkov:skip=CKV_SECRET_6: a secret's name in Key Vault, not its value
var serverSecrets = {
  redis: 'redis-password'
  serviceSecret: 'service-secret'
  emailSecretHashPepper: 'email-pepper'
  jwtHmacSha512PrivateKey: 'jwt-private' // checkov:skip=CKV_SECRET_6: a secret's name in Key Vault, not its value
  jwtRefreshTokenHashPepper: 'jwt-pepper'
  serverSideSessionKeyHashPepper: 'session-pepper'
  geminiApiKey: 'gemini-key'
  adminEmails: 'admin-emails'
  desks: 'desks'
  demoAccounts: 'demo-accounts'
}
var sharedSecrets = [
  for s in items(serverSecrets): {
    name: s.value
    keyVaultUrl: '${vaultUri}secrets/${s.value}'
    identity: appIdentity.id
  }
]
var secrets = concat(sharedSecrets, [
  { name: appLogin.secret, keyVaultUrl: '${vaultUri}secrets/${appLogin.secret}', identity: appIdentity.id }
])
var adminSecrets = concat(sharedSecrets, [
  { name: adminLogin.secret, keyVaultUrl: '${vaultUri}secrets/${adminLogin.secret}', identity: appIdentity.id }
])
var secretEnv = [
  for s in items(serverSecrets): {
    name: 'SERVERPOD_PASSWORD_${s.key}'
    secretRef: s.value
  }
]
var appDbEnv = [
  { name: 'SERVERPOD_DATABASE_USER', value: appLogin.user }
  { name: 'SERVERPOD_PASSWORD_database', secretRef: appLogin.secret }
]
var adminDbEnv = [
  { name: 'SERVERPOD_DATABASE_USER', value: adminLogin.user }
  { name: 'SERVERPOD_PASSWORD_database', secretRef: adminLogin.secret }
]
var serverEnv = concat(
  [
    { name: 'SERVERPOD_RUN_MODE', value: 'production' }
    { name: 'SERVERPOD_LOGGING_MODE', value: 'normal' }
    { name: 'SERVERPOD_API_SERVER_PUBLIC_HOST', value: apiHost }
    { name: 'SERVERPOD_DATABASE_HOST', value: db.properties.fullyQualifiedDomainName }
    { name: 'SERVERPOD_DATABASE_NAME', value: 'findmystuff' }
    { name: 'SERVERPOD_DATABASE_REQUIRE_SSL', value: 'true' }
    { name: 'SERVERPOD_REDIS_ENABLED', value: 'true' }
    { name: 'SERVERPOD_REDIS_HOST', value: redisName }
    { name: 'SERVERPOD_REDIS_PORT', value: '6379' }
    { name: 'SERVERPOD_PASSWORD_signUpOpen', value: signUpOpen ? 'true' : 'false' }
    { name: 'AZURE_STORAGE_ACCOUNT', value: storage.name }
    { name: 'AZURE_CLIENT_ID', value: appIdentity.properties.clientId }
  ],
  secretEnv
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
    workloadProfileName: 'Consumption'
    configuration: {
      triggerType: 'Manual'
      replicaTimeout: 900
      replicaRetryLimit: 0
      manualTriggerConfig: { parallelism: 1, replicaCompletionCount: 1 }
      registries: registries
      secrets: adminSecrets
    }
    template: {
      containers: [
        {
          name: 'migrate'
          image: serverImage
          resources: small
          env: concat(serverEnv, adminDbEnv, [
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
    workloadProfileName: 'Consumption'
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
          env: [{ name: 'REDIS_PASSWORD', secretRef: 'redis-password' }] // checkov:skip=CKV_SECRET_6: a secret's name in Key Vault, not its value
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
    workloadProfileName: 'Consumption'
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
          env: concat(serverEnv, appDbEnv, [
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
    workloadProfileName: 'Consumption'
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
          env: concat(serverEnv, appDbEnv, [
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
    workloadProfileName: 'Consumption'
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

// The web app: the Flutter build behind nginx, always up while hosted. Its
// config.json is written at start-up: the API, and no sign-up.
resource webApp 'Microsoft.App/containerApps@2024-03-01' = if (!migrateOnly) {
  name: webName
  location: location
  identity: identity
  properties: {
    environmentId: env.id
    workloadProfileName: 'Consumption'
    configuration: {
      activeRevisionsMode: 'Single'
      ingress: {
        external: true
        targetPort: 8080
        transport: 'auto'
        allowInsecure: false
      }
      registries: registries
    }
    template: {
      containers: [
        {
          name: 'web'
          image: '${registry.properties.loginServer}/web:${tag}'
          resources: small
          env: [
            { name: 'API_URL', value: 'https://${apiHost}/' }
            { name: 'SIGN_UP', value: signUpOpen ? 'true' : 'false' }
          ]
          probes: [
            {
              type: 'Readiness'
              httpGet: { path: '/', port: 8080 }
              periodSeconds: 10
            }
          ]
        }
      ]
      // Always one running while hosted: opened cold it took about 10 s
      // to wake (about $4 a month more). pause.sh still stops it.
      scale: { minReplicas: 1, maxReplicas: 1 }
    }
  }
}

output apiUrl string = 'https://${apiHost}/'
output agentsUrl string = 'https://${agentsHost}'
output webUrl string = webUrl
output migrateJob string = migrate.name

// FindMyStuff AI on Azure: two one-off jobs inside the private network,
// started by deploy/azure/setup.sh and move-to-private-network.sh. They are
// the only things besides the migrations that sign in as the database
// administrator; the apps never do.
//
//   db-setup  makes the apps' own login, findmystuff_app, which can read and
//             write rows but not create, change or drop tables. Run again
//             after a restore, it grants the copied tables too.
//   db-copy   copies the demo's data from the old public server into the
//             private one, once, into an empty database.

param prefix string = 'findmystuff'
param location string = resourceGroup().location

@description('The old public server to copy from (its host name), or empty when there is none.')
param fromHost string = ''

var unique = uniqueString(resourceGroup().id)

resource env 'Microsoft.App/managedEnvironments@2024-03-01' existing = {
  name: '${prefix}-vnet-env'
}
resource registry 'Microsoft.ContainerRegistry/registries@2023-07-01' existing = {
  name: '${prefix}${unique}'
}
resource db 'Microsoft.DBforPostgreSQL/flexibleServers@2024-08-01' existing = {
  name: '${prefix}-pg-${take(unique, 6)}'
}
resource appIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' existing = {
  name: '${prefix}-app'
}
var vaultUri = 'https://${prefix}-${take(unique, 8)}${environment().suffixes.keyvaultDns}/'

// The Postgres client, copied into the registry by setup.sh.
var image = '${registry.properties.loginServer}/postgres:16-alpine'

var secrets = [
  for name in ['db-password', 'db-app-password']: {
    name: name
    keyVaultUrl: '${vaultUri}secrets/${name}'
    identity: appIdentity.id
  }
]
var configuration = {
  triggerType: 'Manual'
  replicaTimeout: 1800
  replicaRetryLimit: 0
  manualTriggerConfig: { parallelism: 1, replicaCompletionCount: 1 }
  registries: [{ server: registry.properties.loginServer, identity: appIdentity.id }]
  secrets: secrets
}
var identity = {
  type: 'UserAssigned'
  userAssignedIdentities: { '${appIdentity.id}': {} }
}
// psql and pg_dump read where to sign in from these.
var adminEnv = [
  { name: 'PGHOST', value: db.properties.fullyQualifiedDomainName }
  { name: 'PGDATABASE', value: 'findmystuff' }
  { name: 'PGUSER', value: 'findmystuff' }
  { name: 'PGSSLMODE', value: 'require' }
  { name: 'PGPASSWORD', secretRef: 'db-password' } // checkov:skip=CKV_SECRET_6: a secret's name in Key Vault, not its value
]
var small = { cpu: json('0.25'), memory: '0.5Gi' }

// The same script makes the login in the local Docker stack.
var setupScript = loadTextContent('../db/app-login.sh')

// Refuses a database that already has tables, so it can't copy twice.
var copyScript = '''
set -eu
tables="$(psql -tAc "SELECT count(*) FROM information_schema.tables WHERE table_schema = 'public'")"
if [ "$tables" != 0 ]; then
  echo "The private database already has $tables tables: nothing copied." >&2
  exit 1
fi
pg_dump --host="$FROM_HOST" --format=custom --schema=public \
  --no-owner --no-privileges --no-comments --file=/tmp/demo.dump
pg_restore --no-owner --no-privileges --exit-on-error \
  --dbname=findmystuff /tmp/demo.dump
echo "copied: $(psql -tAc "SELECT count(*) FROM information_schema.tables WHERE table_schema = 'public'") tables"
'''

resource setup 'Microsoft.App/jobs@2024-03-01' = {
  name: '${prefix}-db-setup'
  location: location
  identity: identity
  properties: {
    environmentId: env.id
    workloadProfileName: 'Consumption'
    configuration: configuration
    template: {
      containers: [
        {
          name: 'db-setup'
          image: image
          resources: small
          command: ['/bin/sh', '-c', setupScript]
          env: concat(adminEnv, [{ name: 'APP_PASSWORD', secretRef: 'db-app-password' }]) // checkov:skip=CKV_SECRET_6: a secret's name in Key Vault, not its value
        }
      ]
    }
  }
}

resource copy 'Microsoft.App/jobs@2024-03-01' = if (!empty(fromHost)) {
  name: '${prefix}-db-copy'
  location: location
  identity: identity
  properties: {
    environmentId: env.id
    workloadProfileName: 'Consumption'
    configuration: configuration
    template: {
      containers: [
        {
          name: 'db-copy'
          image: image
          resources: small
          command: ['/bin/sh', '-c', copyScript]
          env: concat(adminEnv, [{ name: 'FROM_HOST', value: fromHost }])
        }
      ]
    }
  }
}

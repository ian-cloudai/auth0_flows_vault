# Auth0 Flows Vault

Ruby client for the [Auth0 Management API v2](https://auth0.com/docs/api/management/v2) Flows Vault Connections endpoints.

The official `auth0` Ruby gem does not cover Flows, Forms, or Vault endpoints. This gem fills that gap with a clean, idiomatic Ruby interface for managing Auth0 vault connections — the secure credential store that powers Auth0 Forms and Flows.

## Installation

```ruby
gem "auth0_flows_vault"
```

## Configuration

```ruby
Auth0FlowsVault.configure do |config|
  config.domain        = "mytenant.auth0.com"
  config.client_id     = "your_m2m_client_id"
  config.client_secret = "your_m2m_client_secret"
  config.cache_store   = Rails.cache  # optional, for token caching
end
```

Or via environment variables: `AUTH0_DOMAIN`, `AUTH0_CLIENT_ID`, `AUTH0_CLIENT_SECRET`.

### Auth0 Setup

1. Create a **Machine-to-Machine Application** in your Auth0 Dashboard
2. Authorize it for the **Auth0 Management API**
3. Grant scopes: `read:flows_vault_connections`, `create:flows_vault_connections`, `update:flows_vault_connections`, `delete:flows_vault_connections`

## Usage

```ruby
client = Auth0FlowsVault::Client.new

# List all vault connections
connections = client.list
connections.each { |c| puts "#{c.name} (#{c.app_id}) - ready: #{c.ready?}" }

# Get a specific connection
conn = client.get("ac_42HT5oiobDyUs8ASwEEWK0")

# Create a connection
conn = client.create(
  app_id: "SENDGRID",
  name: "Production Email",
  setup: { api_key: "SG.xxx", type: "API_KEY" }
)

# Update a connection
client.update("ac_xxx", name: "Updated Name", setup: { api_key: "SG.new" })

# Delete a connection
client.delete("ac_xxx")
```

### Provider Helpers

```ruby
# Auth0 M2M
client.create_auth0_m2m(name: "Internal", domain: "tenant.auth0.com",
                         client_id: "xxx", client_secret: "xxx")

# HTTP with Client Credentials
client.create_http_client_credentials(name: "My API", token_url: "https://...",
                                       client_id: "xxx", client_secret: "xxx")

# HTTP with API Key
client.create_http_api_key(name: "Service", api_key: "key-xxx")

# SendGrid, Twilio, Slack, Stripe
client.create_sendgrid(name: "Email", api_key: "SG.xxx")
client.create_twilio(name: "SMS", account_sid: "AC...", auth_token: "xxx")
client.create_slack(name: "Notifications", bot_token: "xoxb-xxx")
client.create_stripe(name: "Payments", api_key: "sk_xxx")
```

### Supported Providers

`ACTIVECAMPAIGN`, `AIRTABLE`, `AUTH0`, `BIGQUERY`, `CLEARBIT`, `DOCUSIGN`, `GOOGLE_SHEETS`, `HTTP`, `HUBSPOT`, `JWT`, `MAILCHIMP`, `MAILJET`, `PIPEDRIVE`, `SALESFORCE`, `SENDGRID`, `SLACK`, `STRIPE`, `TELEGRAM`, `TWILIO`, `WHATSAPP`, `ZAPIER`

### Error Handling

```ruby
begin
  client.get("nonexistent")
rescue Auth0FlowsVault::NotFoundError => e
  puts e.message
rescue Auth0FlowsVault::RateLimitError => e
  sleep e.retry_after
  retry
rescue Auth0FlowsVault::AuthenticationError => e
  puts "Check your M2M credentials: #{e.message}"
end
```

## Security

- The `setup` field (containing secrets) is **write-only** in the Auth0 API. It is never returned in GET responses.
- M2M tokens are cached and refreshed 5 minutes before expiry.
- Only the 4 vault-specific scopes are requested, not full Management API access.

## License

MIT License. See [LICENSE](LICENSE).

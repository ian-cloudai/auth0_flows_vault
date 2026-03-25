# Changelog

## [0.1.0] - 2026-03-25

### Added
- Initial release
- `Auth0FlowsVault::Client` with CRUD operations for vault connections
- `Auth0FlowsVault::TokenManager` with M2M Client Credentials flow and token caching
- `Auth0FlowsVault::VaultConnection` resource object
- `Auth0FlowsVault::Providers` constants for all 22 supported providers
- Provider helper methods: `create_auth0_m2m`, `create_http_client_credentials`, `create_http_api_key`, `create_sendgrid`, `create_twilio`, `create_slack`, `create_stripe`
- Error hierarchy with `RateLimitError#retry_after`
- Global and per-instance configuration
- In-memory and external cache store support for tokens

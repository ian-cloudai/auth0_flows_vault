# frozen_string_literal: true

require "webmock/rspec"
require "auth0_flows_vault"

WebMock.disable_net_connect!

RSpec.configure do |config|
  config.before(:each) do
    Auth0FlowsVault.reset!
  end
end

# Helper to stub Auth0 token endpoint
def stub_token_request(domain: "test.auth0.com", token: "test-access-token", expires_in: 86_400)
  stub_request(:post, "https://#{domain}/oauth/token")
    .to_return(
      status: 200,
      headers: { "Content-Type" => "application/json" },
      body: {
        access_token: token,
        token_type: "Bearer",
        expires_in: expires_in,
        scope: Auth0FlowsVault::TokenManager::SCOPES.join(" ")
      }.to_json
    )
end

# Helper to build a configured client with stubbed token
def build_client(domain: "test.auth0.com", client_id: "test-id", client_secret: "test-secret")
  stub_token_request(domain: domain)
  Auth0FlowsVault::Client.new(domain: domain, client_id: client_id, client_secret: client_secret)
end

# Sample vault connection response
def sample_vault_connection(overrides = {})
  {
    "id" => "ac_42HT5oiobDyUs8ASwEEWK0",
    "app_id" => "SENDGRID",
    "name" => "Production Email",
    "account_name" => nil,
    "environment" => nil,
    "fingerprint" => "fp_123",
    "ready" => true,
    "created_at" => "2026-03-25T10:00:00.000Z",
    "updated_at" => "2026-03-25T10:00:00.000Z"
  }.merge(overrides)
end

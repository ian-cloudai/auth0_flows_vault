# frozen_string_literal: true

require "spec_helper"

RSpec.describe Auth0FlowsVault::Client do
  let(:domain) { "test.auth0.com" }
  let(:base_url) { "https://#{domain}/api/v2/flows/vault/connections" }

  before { stub_token_request(domain: domain) }

  subject(:client) do
    described_class.new(domain: domain, client_id: "test-id", client_secret: "test-secret")
  end

  describe "initialization" do
    it "raises ConfigurationError without domain" do
      expect { described_class.new(domain: nil, client_id: "id", client_secret: "s") }
        .to raise_error(Auth0FlowsVault::ConfigurationError, /domain/)
    end

    it "raises ConfigurationError without client_id" do
      expect { described_class.new(domain: "x.auth0.com", client_id: nil, client_secret: "s") }
        .to raise_error(Auth0FlowsVault::ConfigurationError, /client_id/)
    end

    it "raises ConfigurationError without client_secret" do
      expect { described_class.new(domain: "x.auth0.com", client_id: "id", client_secret: nil) }
        .to raise_error(Auth0FlowsVault::ConfigurationError, /client_secret/)
    end

    it "uses global configuration when no args" do
      Auth0FlowsVault.configure do |c|
        c.domain = domain
        c.client_id = "global-id"
        c.client_secret = "global-secret"
      end

      c = described_class.new
      expect(c).to be_a(described_class)
    end
  end

  describe "#list" do
    it "returns vault connections" do
      stub_request(:get, base_url)
        .to_return(status: 200, body: [sample_vault_connection].to_json,
                   headers: { "Content-Type" => "application/json" })

      results = client.list
      expect(results.length).to eq(1)
      expect(results.first).to be_a(Auth0FlowsVault::VaultConnection)
      expect(results.first.name).to eq("Production Email")
    end

    it "passes pagination params" do
      stub = stub_request(:get, "#{base_url}?page=1&per_page=10")
        .to_return(status: 200, body: [].to_json,
                   headers: { "Content-Type" => "application/json" })

      client.list(page: 1, per_page: 10)
      expect(stub).to have_been_requested
    end

    it "handles empty response" do
      stub_request(:get, base_url)
        .to_return(status: 200, body: [].to_json,
                   headers: { "Content-Type" => "application/json" })

      expect(client.list).to eq([])
    end
  end

  describe "#get" do
    it "returns a single vault connection" do
      stub_request(:get, "#{base_url}/ac_123")
        .to_return(status: 200, body: sample_vault_connection("id" => "ac_123").to_json,
                   headers: { "Content-Type" => "application/json" })

      conn = client.get("ac_123")
      expect(conn.id).to eq("ac_123")
    end

    it "raises NotFoundError for 404" do
      stub_request(:get, "#{base_url}/ac_missing")
        .to_return(status: 404, body: { message: "Not found" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      expect { client.get("ac_missing") }.to raise_error(Auth0FlowsVault::NotFoundError)
    end
  end

  describe "#create" do
    it "creates a vault connection" do
      stub_request(:post, base_url)
        .to_return(status: 201, body: sample_vault_connection.to_json,
                   headers: { "Content-Type" => "application/json" })

      conn = client.create(app_id: "SENDGRID", name: "Test", setup: { api_key: "SG.xxx" })
      expect(conn).to be_a(Auth0FlowsVault::VaultConnection)
      expect(conn.app_id).to eq("SENDGRID")
    end

    it "sends setup in request body" do
      stub = stub_request(:post, base_url)
        .with(body: hash_including("app_id" => "TWILIO", "setup" => { "account_sid" => "AC123" }))
        .to_return(status: 201, body: sample_vault_connection("app_id" => "TWILIO").to_json,
                   headers: { "Content-Type" => "application/json" })

      client.create(app_id: "TWILIO", name: "SMS", setup: { account_sid: "AC123" })
      expect(stub).to have_been_requested
    end

    it "raises ValidationError for 400" do
      stub_request(:post, base_url)
        .to_return(status: 400, body: { message: "Invalid app_id" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      expect { client.create(app_id: "INVALID", name: "X", setup: {}) }
        .to raise_error(Auth0FlowsVault::ValidationError, /Invalid app_id/)
    end
  end

  describe "#update" do
    it "updates a vault connection" do
      stub_request(:patch, "#{base_url}/ac_123")
        .to_return(status: 200, body: sample_vault_connection("name" => "Updated").to_json,
                   headers: { "Content-Type" => "application/json" })

      conn = client.update("ac_123", name: "Updated")
      expect(conn.name).to eq("Updated")
    end
  end

  describe "#delete" do
    it "deletes a vault connection" do
      stub_request(:delete, "#{base_url}/ac_123")
        .to_return(status: 204, body: nil)

      expect(client.delete("ac_123")).to be true
    end
  end

  describe "error handling" do
    it "raises AuthenticationError for 401" do
      stub_request(:get, base_url)
        .to_return(status: 401, body: { error: "Unauthorized" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      expect { client.list }.to raise_error(Auth0FlowsVault::AuthenticationError)
    end

    it "raises AuthenticationError for 403" do
      stub_request(:get, base_url)
        .to_return(status: 403, body: { error: "Forbidden" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      expect { client.list }.to raise_error(Auth0FlowsVault::AuthenticationError, /scopes/)
    end

    it "raises RateLimitError for 429 with retry_after" do
      stub_request(:get, base_url)
        .to_return(status: 429, body: { message: "Too many requests" }.to_json,
                   headers: { "Content-Type" => "application/json", "retry-after" => "5" })

      expect { client.list }.to raise_error(Auth0FlowsVault::RateLimitError) do |e|
        expect(e.retry_after).to eq(5)
      end
    end

    it "raises ServerError for 500" do
      stub_request(:get, base_url)
        .to_return(status: 500, body: { message: "Internal error" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      expect { client.list }.to raise_error(Auth0FlowsVault::ServerError)
    end
  end

  describe "provider helpers" do
    before do
      stub_request(:post, base_url)
        .to_return(status: 201, body: sample_vault_connection.to_json,
                   headers: { "Content-Type" => "application/json" })
    end

    it "#create_sendgrid sends correct setup" do
      client.create_sendgrid(name: "Email", api_key: "SG.key")
      expect(WebMock).to have_requested(:post, base_url)
        .with(body: hash_including("app_id" => "SENDGRID",
                                    "setup" => { "api_key" => "SG.key", "type" => "API_KEY" }))
    end

    it "#create_twilio sends correct setup" do
      client.create_twilio(name: "SMS", account_sid: "AC1", auth_token: "tok")
      expect(WebMock).to have_requested(:post, base_url)
        .with(body: hash_including("app_id" => "TWILIO",
                                    "setup" => { "account_sid" => "AC1", "auth_token" => "tok" }))
    end

    it "#create_slack sends correct setup" do
      client.create_slack(name: "Notify", bot_token: "xoxb-123")
      expect(WebMock).to have_requested(:post, base_url)
        .with(body: hash_including("app_id" => "SLACK"))
    end

    it "#create_stripe sends correct setup" do
      client.create_stripe(name: "Pay", api_key: "sk_test")
      expect(WebMock).to have_requested(:post, base_url)
        .with(body: hash_including("app_id" => "STRIPE"))
    end

    it "#create_http_api_key sends correct setup" do
      client.create_http_api_key(name: "API", api_key: "key-123")
      expect(WebMock).to have_requested(:post, base_url)
        .with(body: hash_including("app_id" => "HTTP",
                                    "setup" => hash_including("type" => "API_KEY")))
    end

    it "#create_http_client_credentials sends correct setup" do
      client.create_http_client_credentials(
        name: "OAuth API", token_url: "https://example.com/token",
        client_id: "cid", client_secret: "csec"
      )
      expect(WebMock).to have_requested(:post, base_url)
        .with(body: hash_including("setup" => hash_including("type" => "CLIENT_CREDENTIALS")))
    end

    it "#create_auth0_m2m sends correct setup" do
      client.create_auth0_m2m(name: "M2M", domain: "t.auth0.com",
                               client_id: "cid", client_secret: "csec")
      expect(WebMock).to have_requested(:post, base_url)
        .with(body: hash_including("app_id" => "AUTH0",
                                    "setup" => hash_including("type" => "OAUTH_APP")))
    end
  end
end

# frozen_string_literal: true

require "spec_helper"

RSpec.describe Auth0FlowsVault::TokenManager do
  let(:domain) { "test.auth0.com" }
  let(:client_id) { "test-client-id" }
  let(:client_secret) { "test-client-secret" }
  let(:manager) { described_class.new(domain: domain, client_id: client_id, client_secret: client_secret) }

  describe "#access_token" do
    it "fetches a token via client credentials" do
      stub_token_request(domain: domain, token: "my-token")

      expect(manager.access_token).to eq("my-token")
    end

    it "caches the token in memory" do
      stub = stub_token_request(domain: domain, token: "cached-token")

      manager.access_token
      manager.access_token

      expect(stub).to have_been_requested.once
    end

    it "raises AuthenticationError on failure" do
      stub_request(:post, "https://#{domain}/oauth/token")
        .to_return(status: 401, body: { error: "access_denied" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      expect { manager.access_token }.to raise_error(Auth0FlowsVault::AuthenticationError)
    end

    it "raises ConnectionError on network failure" do
      stub_request(:post, "https://#{domain}/oauth/token").to_timeout

      expect { manager.access_token }.to raise_error(Auth0FlowsVault::ConnectionError)
    end

    it "sends correct scopes" do
      stub = stub_token_request(domain: domain)

      manager.access_token

      expect(stub).to have_been_requested
      expect(WebMock).to have_requested(:post, "https://#{domain}/oauth/token")
        .with(body: hash_including("scope" => Auth0FlowsVault::TokenManager::SCOPES.join(" ")))
    end
  end

  describe "#clear!" do
    it "clears the cached token" do
      stub_token_request(domain: domain, token: "token-1")
      manager.access_token

      manager.clear!
      stub_token_request(domain: domain, token: "token-2")

      expect(manager.access_token).to eq("token-2")
    end
  end

  context "with external cache store" do
    let(:cache) { {} }
    let(:cache_store) do
      double("cache_store").tap do |cs|
        allow(cs).to receive(:read) { |key| cache[key] }
        allow(cs).to receive(:write) { |key, val, **_opts| cache[key] = val }
        allow(cs).to receive(:delete) { |key| cache.delete(key) }
      end
    end
    let(:manager) do
      described_class.new(domain: domain, client_id: client_id,
                          client_secret: client_secret, cache_store: cache_store)
    end

    it "uses the cache store" do
      stub_token_request(domain: domain, token: "stored-token")

      manager.access_token

      expect(cache_store).to have_received(:write).once
      expect(cache.values).to include("stored-token")
    end
  end
end

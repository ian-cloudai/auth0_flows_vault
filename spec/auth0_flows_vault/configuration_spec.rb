# frozen_string_literal: true

require "spec_helper"

RSpec.describe Auth0FlowsVault::Configuration do
  subject(:config) { described_class.new }

  it "has nil defaults" do
    clean_config = described_class.new
    # Clear ENV influence
    allow(ENV).to receive(:[]).and_return(nil)
    allow(ENV).to receive(:fetch).and_return(nil)
    fresh = described_class.allocate
    fresh.send(:initialize)
    expect(fresh.cache_store).to be_nil
    expect(fresh.logger).to be_nil
  end

  it "derives audience from domain" do
    config.domain = "mytenant.auth0.com"
    expect(config.audience).to eq("https://mytenant.auth0.com/api/v2/")
  end

  it "allows explicit audience override" do
    config.domain = "mytenant.auth0.com"
    config.audience = "https://custom-audience/"
    expect(config.audience).to eq("https://custom-audience/")
  end

  describe "#validate!" do
    it "raises when domain is missing" do
      config.domain = nil
      config.client_id = "id"
      config.client_secret = "secret"
      expect { config.validate! }.to raise_error(Auth0FlowsVault::ConfigurationError, /domain/)
    end

    it "raises when client_id is missing" do
      config.domain = "test.auth0.com"
      config.client_id = nil
      config.client_secret = "secret"
      expect { config.validate! }.to raise_error(Auth0FlowsVault::ConfigurationError, /client_id/)
    end

    it "raises when client_secret is missing" do
      config.domain = "test.auth0.com"
      config.client_id = "id"
      config.client_secret = nil
      expect { config.validate! }.to raise_error(Auth0FlowsVault::ConfigurationError, /client_secret/)
    end

    it "passes with all required fields" do
      config.domain = "test.auth0.com"
      config.client_id = "id"
      config.client_secret = "secret"
      expect { config.validate! }.not_to raise_error
    end
  end
end

RSpec.describe Auth0FlowsVault do
  it "allows global configuration" do
    Auth0FlowsVault.configure do |config|
      config.domain = "my.auth0.com"
      config.client_id = "cid"
      config.client_secret = "csec"
    end

    expect(Auth0FlowsVault.configuration.domain).to eq("my.auth0.com")
    expect(Auth0FlowsVault.configuration.client_id).to eq("cid")
  end

  it "resets configuration" do
    Auth0FlowsVault.configure { |c| c.domain = "old.auth0.com" }
    Auth0FlowsVault.reset!
    expect(Auth0FlowsVault.configuration.domain).not_to eq("old.auth0.com")
  end
end

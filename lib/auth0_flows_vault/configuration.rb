# frozen_string_literal: true

module Auth0FlowsVault
  class Configuration
    attr_accessor :domain, :client_id, :client_secret, :audience, :cache_store, :logger

    def initialize
      @domain = ENV["AUTH0_DOMAIN"]
      @client_id = ENV["AUTH0_CLIENT_ID"]
      @client_secret = ENV["AUTH0_CLIENT_SECRET"]
      @audience = nil
      @cache_store = nil
      @logger = nil
    end

    def audience
      @audience || (domain ? "https://#{domain}/api/v2/" : nil)
    end

    def validate!
      raise ConfigurationError, "domain is required" if domain.nil? || domain.empty?
      raise ConfigurationError, "client_id is required" if client_id.nil? || client_id.empty?
      raise ConfigurationError, "client_secret is required" if client_secret.nil? || client_secret.empty?
    end
  end
end

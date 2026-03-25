# frozen_string_literal: true

require "faraday"

module Auth0FlowsVault
  class TokenManager
    SCOPES = %w[
      read:flows_vault_connections
      create:flows_vault_connections
      update:flows_vault_connections
      delete:flows_vault_connections
    ].freeze

    def initialize(domain:, client_id:, client_secret:, audience: nil, cache_store: nil)
      @domain = domain
      @client_id = client_id
      @client_secret = client_secret
      @audience = audience || "https://#{domain}/api/v2/"
      @cache_store = cache_store
      @cached_token = nil
      @cached_expires_at = nil
    end

    def access_token
      cached = read_cache
      return cached if cached

      token_data = fetch_token
      write_cache(token_data[:access_token], token_data[:expires_in])
      token_data[:access_token]
    end

    def clear!
      @cached_token = nil
      @cached_expires_at = nil
      @cache_store&.delete(cache_key)
    end

    private

    def fetch_token
      response = token_client.post("/oauth/token", {
        grant_type: "client_credentials",
        client_id: @client_id,
        client_secret: @client_secret,
        audience: @audience,
        scope: SCOPES.join(" ")
      })

      unless response.success?
        raise AuthenticationError,
              "Token fetch failed (#{response.status}): #{response.body}"
      end

      body = response.body
      {
        access_token: body["access_token"],
        expires_in: body["expires_in"] || 86_400,
        token_type: body["token_type"]
      }
    rescue Faraday::Error => e
      raise ConnectionError, "Failed to connect to Auth0: #{e.message}"
    end

    def cache_key
      "auth0_flows_vault:token:#{@domain}:#{@client_id}"
    end

    def read_cache
      # Try external cache store first
      if @cache_store
        @cache_store.read(cache_key)
      elsif @cached_token && @cached_expires_at && Time.now < @cached_expires_at
        @cached_token
      end
    end

    def write_cache(token, expires_in)
      ttl = [expires_in - 300, 60].max # refresh 5 min before expiry

      if @cache_store
        @cache_store.write(cache_key, token, expires_in: ttl)
      else
        @cached_token = token
        @cached_expires_at = Time.now + ttl
      end
    end

    def token_client
      @token_client ||= Faraday.new(url: "https://#{@domain}") do |f|
        f.request :json
        f.response :json, content_type: /\bjson$/
        f.options.timeout = 10
        f.options.open_timeout = 5
        f.adapter Faraday.default_adapter
      end
    end
  end
end

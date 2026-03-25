# frozen_string_literal: true

require "faraday"
require "faraday/retry"

module Auth0FlowsVault
  class Client
    BASE_PATH = "/api/v2/flows/vault/connections"

    def initialize(domain: nil, client_id: nil, client_secret: nil, **options)
      config = Auth0FlowsVault.configuration
      @domain        = domain || config.domain
      @client_id     = client_id || config.client_id
      @client_secret = client_secret || config.client_secret

      raise ConfigurationError, "domain is required" unless @domain && !@domain.empty?
      raise ConfigurationError, "client_id is required" unless @client_id && !@client_id.empty?
      raise ConfigurationError, "client_secret is required" unless @client_secret && !@client_secret.empty?

      @token_manager = TokenManager.new(
        domain: @domain,
        client_id: @client_id,
        client_secret: @client_secret,
        audience: options[:audience],
        cache_store: options[:cache_store] || config.cache_store
      )
    end

    # ── CRUD operations ──────────────────────────────────────────────

    def list(page: nil, per_page: nil)
      params = {}
      params[:page] = page if page
      params[:per_page] = per_page if per_page

      response = request(:get, BASE_PATH, params: params)
      Array(response).map { |data| VaultConnection.new(data) }
    end

    def get(id)
      response = request(:get, "#{BASE_PATH}/#{id}")
      VaultConnection.new(response)
    end

    def create(app_id:, name:, setup:, **options)
      body = { app_id: app_id, name: name, setup: setup }
      body[:account_name] = options[:account_name] if options[:account_name]
      body[:environment] = options[:environment] if options[:environment]
      response = request(:post, BASE_PATH, body: body)
      VaultConnection.new(response)
    end

    def update(id, **attributes)
      response = request(:patch, "#{BASE_PATH}/#{id}", body: attributes)
      VaultConnection.new(response)
    end

    def delete(id)
      request(:delete, "#{BASE_PATH}/#{id}")
      true
    end

    # ── Provider helpers ─────────────────────────────────────────────

    def create_auth0_m2m(name:, domain:, client_id:, client_secret:)
      create(
        app_id: Providers::AUTH0,
        name: name,
        setup: { client_id: client_id, client_secret: client_secret,
                 domain: domain, type: "OAUTH_APP" }
      )
    end

    def create_http_client_credentials(name:, token_url:, client_id:, client_secret:, audience: nil)
      setup = { type: "CLIENT_CREDENTIALS", token_url: token_url,
                client_id: client_id, client_secret: client_secret }
      setup[:audience] = audience if audience
      create(app_id: Providers::HTTP, name: name, setup: setup)
    end

    def create_http_api_key(name:, api_key:, header_name: "X-API-Key")
      create(
        app_id: Providers::HTTP,
        name: name,
        setup: { type: "API_KEY", header_name: header_name, api_key: api_key }
      )
    end

    def create_sendgrid(name:, api_key:)
      create(app_id: Providers::SENDGRID, name: name,
             setup: { api_key: api_key, type: "API_KEY" })
    end

    def create_twilio(name:, account_sid:, auth_token:)
      create(app_id: Providers::TWILIO, name: name,
             setup: { account_sid: account_sid, auth_token: auth_token })
    end

    def create_slack(name:, bot_token:)
      create(app_id: Providers::SLACK, name: name,
             setup: { token: bot_token, type: "API_KEY" })
    end

    def create_stripe(name:, api_key:)
      create(app_id: Providers::STRIPE, name: name,
             setup: { api_key: api_key, type: "API_KEY" })
    end

    private

    def request(method, path, params: {}, body: nil)
      response = connection.public_send(method, path) do |req|
        req.params = params if params.any?
        req.body = body if body
      end

      handle_response(response)
    rescue Faraday::Error => e
      raise ConnectionError, "Connection failed: #{e.message}"
    end

    def handle_response(response)
      case response.status
      when 200..299
        response.body
      when 400, 422
        raise ValidationError, "Validation failed (#{response.status}): #{error_message(response)}"
      when 401
        raise AuthenticationError, "Authentication failed: #{error_message(response)}"
      when 403
        raise AuthenticationError, "Insufficient scopes: #{error_message(response)}"
      when 404
        raise NotFoundError, "Resource not found: #{error_message(response)}"
      when 429
        retry_after = response.headers["retry-after"]&.to_i || 1
        raise RateLimitError.new("Rate limited. Retry after #{retry_after}s", retry_after: retry_after)
      else
        raise ServerError, "Server error (#{response.status}): #{error_message(response)}"
      end
    end

    def error_message(response)
      body = response.body
      if body.is_a?(Hash)
        body["message"] || body["error_description"] || body["error"] || body.to_s
      else
        body.to_s
      end
    end

    def connection
      # Rebuild each time to pick up refreshed tokens
      Faraday.new(url: "https://#{@domain}") do |f|
        f.request :json
        f.request :retry, max: 2, interval: 0.5, backoff_factor: 2,
                          retry_statuses: [502, 503, 504],
                          exceptions: [Faraday::TimeoutError, Faraday::ConnectionFailed]
        f.response :json, content_type: /\bjson$/
        f.headers["Authorization"] = "Bearer #{@token_manager.access_token}"
        f.headers["User-Agent"] = "auth0_flows_vault-ruby/#{Auth0FlowsVault::VERSION}"
        f.options.timeout = 15
        f.options.open_timeout = 5
        f.adapter Faraday.default_adapter
      end
    end
  end
end

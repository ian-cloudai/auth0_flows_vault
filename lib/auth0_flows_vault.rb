# frozen_string_literal: true

require_relative "auth0_flows_vault/version"
require_relative "auth0_flows_vault/configuration"
require_relative "auth0_flows_vault/errors"
require_relative "auth0_flows_vault/providers"
require_relative "auth0_flows_vault/vault_connection"
require_relative "auth0_flows_vault/token_manager"
require_relative "auth0_flows_vault/client"

module Auth0FlowsVault
  class << self
    attr_writer :configuration

    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset!
      @configuration = Configuration.new
    end
  end
end

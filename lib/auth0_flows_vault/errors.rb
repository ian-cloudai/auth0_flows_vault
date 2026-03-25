# frozen_string_literal: true

module Auth0FlowsVault
  class Error < StandardError; end
  class ConfigurationError < Error; end
  class AuthenticationError < Error; end
  class NotFoundError < Error; end
  class ValidationError < Error; end
  class ServerError < Error; end
  class ConnectionError < Error; end

  class RateLimitError < Error
    attr_reader :retry_after

    def initialize(message = nil, retry_after: 1)
      @retry_after = retry_after
      super(message)
    end
  end
end

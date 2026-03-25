# frozen_string_literal: true

module Auth0FlowsVault
  class VaultConnection
    attr_reader :id, :app_id, :name, :account_name, :environment,
                :fingerprint, :ready, :created_at, :updated_at

    def initialize(data = {})
      data = data.transform_keys(&:to_s)
      @id           = data["id"]
      @app_id       = data["app_id"]
      @name         = data["name"]
      @account_name = data["account_name"]
      @environment  = data["environment"]
      @fingerprint  = data["fingerprint"]
      @ready        = data["ready"]
      @created_at   = data["created_at"]
      @updated_at   = data["updated_at"]
    end

    def ready?
      ready == true
    end

    def provider
      app_id
    end

    def to_h
      {
        id: id, app_id: app_id, name: name, account_name: account_name,
        environment: environment, fingerprint: fingerprint, ready: ready,
        created_at: created_at, updated_at: updated_at
      }
    end

    def ==(other)
      other.is_a?(VaultConnection) && id == other.id
    end
  end
end

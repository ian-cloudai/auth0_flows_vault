# frozen_string_literal: true

require_relative "lib/auth0_flows_vault/version"

Gem::Specification.new do |spec|
  spec.name = "auth0_flows_vault"
  spec.version = Auth0FlowsVault::VERSION
  spec.authors = ["IAN Cloud"]
  spec.email = ["jorge@pox.me"]

  spec.summary = "Ruby client for Auth0 Management API v2 Flows Vault Connections"
  spec.description = "Provides a clean, idiomatic Ruby interface to manage Auth0 Forms Vault " \
                     "connections — the secure credential store for Auth0 Flows. Supports all " \
                     "22 providers (SendGrid, Twilio, Stripe, Slack, HTTP, etc.) with typed " \
                     "helper methods and automatic M2M token management."
  spec.homepage = "https://github.com/ian-cloudai/auth0_flows_vault"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/ian-cloudai/auth0_flows_vault"
  spec.metadata["changelog_uri"] = "https://github.com/ian-cloudai/auth0_flows_vault/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir.chdir(__dir__) do
    Dir["{lib}/**/*", "LICENSE", "README.md", "CHANGELOG.md"]
  end

  spec.require_paths = ["lib"]

  spec.add_dependency "faraday", ">= 1.0", "< 3.0"
  spec.add_dependency "faraday-retry", ">= 1.0", "< 3.0"
end

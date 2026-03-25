# frozen_string_literal: true

module Auth0FlowsVault
  module Providers
    ACTIVECAMPAIGN = "ACTIVECAMPAIGN"
    AIRTABLE       = "AIRTABLE"
    AUTH0          = "AUTH0"
    BIGQUERY       = "BIGQUERY"
    CLEARBIT       = "CLEARBIT"
    DOCUSIGN       = "DOCUSIGN"
    GOOGLE_SHEETS  = "GOOGLE_SHEETS"
    HTTP           = "HTTP"
    HUBSPOT        = "HUBSPOT"
    JWT            = "JWT"
    MAILCHIMP      = "MAILCHIMP"
    MAILJET        = "MAILJET"
    PIPEDRIVE      = "PIPEDRIVE"
    SALESFORCE     = "SALESFORCE"
    SENDGRID       = "SENDGRID"
    SLACK          = "SLACK"
    STRIPE         = "STRIPE"
    TELEGRAM       = "TELEGRAM"
    TWILIO         = "TWILIO"
    WHATSAPP       = "WHATSAPP"
    ZAPIER         = "ZAPIER"

    ALL = constants.map { |c| const_get(c) }.freeze
  end
end

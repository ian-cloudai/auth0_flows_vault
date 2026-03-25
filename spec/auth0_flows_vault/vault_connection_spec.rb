# frozen_string_literal: true

require "spec_helper"

RSpec.describe Auth0FlowsVault::VaultConnection do
  let(:data) { sample_vault_connection }
  subject(:connection) { described_class.new(data) }

  it "parses all fields" do
    expect(connection.id).to eq("ac_42HT5oiobDyUs8ASwEEWK0")
    expect(connection.app_id).to eq("SENDGRID")
    expect(connection.name).to eq("Production Email")
    expect(connection.ready).to eq(true)
    expect(connection.fingerprint).to eq("fp_123")
  end

  it "handles symbol keys" do
    conn = described_class.new(id: "ac_1", app_id: "HTTP", name: "Test", ready: false)
    expect(conn.id).to eq("ac_1")
    expect(conn.app_id).to eq("HTTP")
  end

  describe "#ready?" do
    it "returns true when ready is true" do
      expect(connection.ready?).to be true
    end

    it "returns false when ready is false" do
      conn = described_class.new(data.merge("ready" => false))
      expect(conn.ready?).to be false
    end

    it "returns false when ready is nil" do
      conn = described_class.new(data.merge("ready" => nil))
      expect(conn.ready?).to be false
    end
  end

  describe "#provider" do
    it "returns app_id" do
      expect(connection.provider).to eq("SENDGRID")
    end
  end

  describe "#to_h" do
    it "returns a hash of all attributes" do
      h = connection.to_h
      expect(h[:id]).to eq("ac_42HT5oiobDyUs8ASwEEWK0")
      expect(h[:app_id]).to eq("SENDGRID")
      expect(h[:name]).to eq("Production Email")
      expect(h[:ready]).to eq(true)
    end
  end

  describe "#==" do
    it "compares by id" do
      other = described_class.new(data)
      expect(connection).to eq(other)
    end

    it "is not equal with different id" do
      other = described_class.new(data.merge("id" => "ac_different"))
      expect(connection).not_to eq(other)
    end
  end
end

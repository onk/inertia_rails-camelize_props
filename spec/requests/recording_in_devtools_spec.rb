# frozen_string_literal: true

require "tmpdir"

RSpec.describe "recording a request in DevTools", type: :request do
  around do |example|
    config = InertiaRails::Devtools.config
    saved = [config.enabled, config.authorize, config.storage_path]
    Dir.mktmpdir do |storage_path|
      config.enabled = true
      config.authorize = -> { true }
      config.storage_path = storage_path
      example.run
    end
  ensure
    config.enabled, config.authorize, config.storage_path = saved
  end

  def recorded_entry
    InertiaRails::Devtools.store.read(response.headers["x-inertia-devtools-id"])
  end

  it "records a form body under the names it was sent with" do
    post "/camelized_props/create", params: { mediaItem: { mediaId: 1 } }, headers: { "X-Inertia" => "true" }

    expect(recorded_entry.dig("http", "requestBody", "value")).to eq("mediaItem" => { "mediaId" => "1" })
  end

  describe "masking a value whose underscored name is to be redacted" do
    let(:body) { { user: { apiKey: "a secret" } } }
    let(:masked) { { "user" => { "apiKey" => "[REDACTED]" } } }

    it "masks it in a form body" do
      post "/camelized_props/echoed", params: body, headers: { "X-Inertia" => "true" }

      expect(recorded_entry.dig("http", "requestBody", "value")).to eq(masked)
    end

    it "masks it in a JSON body" do
      post "/camelized_props/echoed", params: body, headers: { "X-Inertia" => "true" }, as: :json

      expect(recorded_entry.dig("http", "requestBody", "value")).to eq(masked)
    end

    it "masks it in the props" do
      get "/recorded_props", headers: { "X-Inertia" => "true" }

      expect(recorded_entry.dig("propValues", "apiKey")).to eq("[REDACTED]")
    end
  end

  describe "linking a prop to where it is declared" do
    let(:controller_file) { Rails.root.join("app/controllers/recorded_props_controller.rb").to_s }

    before { get "/recorded_props", headers: { "X-Inertia" => "true" } }

    it "links a shared prop to the line its key is on" do
      expect(recorded_entry.dig("props", "accountName", "shareSource")).to eq("file" => controller_file, "line" => 6)
    end

    it "links a rendered prop to the line its key is on" do
      expect(recorded_entry.dig("props", "userProfile.firstName", "renderSource"))
        .to eq("file" => controller_file, "line" => 15)
    end

    it "links a serialized prop to where the serializer declared it" do
      expect(recorded_entry.dig("props", "profileCard.displayName", "renderSource"))
        .to eq("file" => controller_file, "line" => 9)
    end
  end
end

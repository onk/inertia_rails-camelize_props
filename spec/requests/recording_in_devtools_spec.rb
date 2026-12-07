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
end

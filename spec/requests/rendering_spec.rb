# frozen_string_literal: true

RSpec.describe "rendering an Inertia response", type: :request do
  it "renders the page as JSON" do
    get "/props/plain", headers: { "X-Inertia" => "true" }

    expect(response.parsed_body["component"]).to eq("TestComponent")
  end
end

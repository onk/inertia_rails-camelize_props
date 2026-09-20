# frozen_string_literal: true

RSpec.describe "camelizing props", type: :request do
  let(:headers) { { "X-Inertia" => "true" } }

  it "camelizes the prop names and the keys inside their values" do
    get "/camelized_props/plain", headers: headers

    expect(response.parsed_body["props"]).to eq(
      "mediaList" => [{ "mediaId" => 1, "createdAt" => "2026-09-21" }],
      "currentUser" => { "firstName" => "onk" },
      "posts" => []
    )
  end

  it "leaves the props alone unless the option is on" do
    get "/props/plain", headers: headers

    expect(response.parsed_body["props"]).to eq(
      "media_list" => [{ "media_id" => 1, "created_at" => "2026-09-21" }],
      "current_user" => { "first_name" => "onk" },
      "posts" => []
    )
  end
end

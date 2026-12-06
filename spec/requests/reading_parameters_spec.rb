# frozen_string_literal: true

RSpec.describe "reading the parameters a form submitted", type: :request do
  let(:headers) { { "X-Inertia" => "true" } }

  it "finds them under the names the client was given" do
    post "/camelized_props/create",
         params: { mediaItem: { mediaId: 1, createdAt: "2026-09-21" } },
         headers: headers

    expect(response.parsed_body["props"]["mediaList"]).to eq(
      [{ "mediaId" => "1", "createdAt" => "2026-09-21" }]
    )
  end

  it "still finds them under the names the application declared" do
    post "/camelized_props/create",
         params: { media_item: { media_id: 1, created_at: "2026-09-21" } },
         headers: headers

    expect(response.parsed_body["props"]["mediaList"]).to eq(
      [{ "mediaId" => "1", "createdAt" => "2026-09-21" }]
    )
  end

  it "leaves parameters alone for a controller that did not ask for camelizing" do
    post "/props/create", params: { mediaItem: { mediaId: 1 } }, headers: headers

    expect(response).to have_http_status(:bad_request)
  end

  it "satisfies expect, including a nested declaration" do
    post "/camelized_props/expected",
         params: { mediaItem: { mediaId: 1, nestedThings: [{ thingName: "a" }] } },
         headers: headers

    expect(response.parsed_body["props"]).to eq(
      "mediaList" => [{ "mediaId" => "1", "nestedThings" => [{ "thingName" => "a" }] }],
      "firstThingName" => "a"
    )
  end

  it "keeps a JSON body out of the wrapper a controller of the same name would add" do
    post "/media_items", params: { mediaItem: { mediaId: 1 } }, headers: headers, as: :json

    expect(response.parsed_body.dig("props", "mediaList")).to eq([{ "mediaId" => 1 }])
  end

  it "wraps a flat JSON body under the names the application declared" do
    post "/media_items", params: { mediaId: 1 }, headers: headers, as: :json

    expect(response.parsed_body.dig("props", "mediaList")).to eq([{ "mediaId" => 1 }])
  end

  it "renames them for code that never names them" do
    post "/camelized_props/enumerated",
         params: { mediaItem: { mediaId: 1, createdAt: "2026-09-21" } },
         headers: headers

    expect(response.parsed_body["props"]["mediaList"]).to eq(%w[media_id created_at])
  end
end

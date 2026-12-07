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

  it "drops the names that are not camelCase" do
    post "/camelized_props/echoed", params: { media_item: { media_id: 1 }, mediaID: 1 }, headers: headers

    expect(response.parsed_body["keys"]).not_to include("media_item", "media_id")
  end

  it "leaves the query string under the names it arrived with" do
    post "/camelized_props/echoed?sortBy=name",
         params: { mediaItem: { mediaId: 1 } },
         headers: headers

    expect(response.parsed_body["keys"]).to include("sortBy", "media_item")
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

  it "does not warn about the key ParamsWrapper would add to a JSON body" do
    allow(Rails.logger).to receive(:warn).and_call_original

    post "/media_items", params: { mediaItem: { mediaId: 1 } }, headers: headers, as: :json

    expect(Rails.logger).not_to have_received(:warn).with(/Dropped the parameter/)
  end

  it "leaves a body that does not parse to the controller's rescue_from" do
    post "/media_items", params: "{", headers: headers.merge("CONTENT_TYPE" => "application/json")

    expect(response).to have_http_status(:unprocessable_content)
  end

  it "renames them for code that never names them" do
    post "/camelized_props/enumerated",
         params: { mediaItem: { mediaId: 1, createdAt: "2026-09-21" } },
         headers: headers

    expect(response.parsed_body["props"]["mediaList"]).to eq(%w[media_id created_at])
  end
end

# frozen_string_literal: true

RSpec.describe "parameters from outside the conversation", type: :request do
  it "leaves them under the names they arrived with" do
    post "/camelized_props/echoed", params: { mediaItem: { mediaId: 1 } }

    expect(response.parsed_body["keys"]).to include("mediaItem")
  end

  it "renames them once the request is part of it" do
    post "/camelized_props/echoed",
         params: { mediaItem: { mediaId: 1 } },
         headers: { "X-Inertia" => "true" }

    expect(response.parsed_body["keys"]).to include("media_item")
  end
end

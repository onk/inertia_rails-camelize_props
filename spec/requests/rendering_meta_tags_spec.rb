# frozen_string_literal: true

# Inertia Rails carries the meta tags a controller declared inside the props,
# under a name of its own, and reads them back by that name in two places.
RSpec.describe "rendering the meta tags a controller declared", type: :request do
  it "reaches the head of the initial HTML" do
    get "/camelized_props/meta_tagged"

    expect(response.body).to include('name="description"')
  end

  it "reaches the client under the name it was stored by" do
    get "/camelized_props/meta_tagged", headers: { "X-Inertia" => "true" }

    expect(response.parsed_body["props"]).to have_key("_inertia_meta")
  end
end

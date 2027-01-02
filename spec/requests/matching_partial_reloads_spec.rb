# frozen_string_literal: true

RSpec.describe "matching the names a partial reload asks for", type: :request do
  let(:partial_headers) do
    { "X-Inertia" => "true", "X-Inertia-Partial-Component" => "TestComponent" }
  end

  def props_for(headers)
    get "/camelized_props/plain", headers: partial_headers.merge(headers)
    response.parsed_body["props"].keys
  end

  describe "the names it was given" do
    it "returns the props asked for by their camelCase names" do
      expect(props_for("X-Inertia-Partial-Data" => "mediaList,posts")).to contain_exactly("mediaList", "posts")
    end

    it "omits the props excepted by their camelCase names" do
      expect(props_for("X-Inertia-Partial-Except" => "mediaList")).to contain_exactly("currentUser", "posts")
    end

    it "returns a name inside what a prop returns, asked for by its camelCase path, and nothing beside it" do
      get "/camelized_props/nested", headers: partial_headers.merge("X-Inertia-Partial-Data" => "userProfile.firstName")

      expect(response.parsed_body["props"]).to eq("userProfile" => { "firstName" => "onk" })
    end
  end

  describe "resetting a merge prop" do
    it "reports the reset under the camelCase name" do
      get "/camelized_props/merged",
          headers: partial_headers.merge("X-Inertia-Reset" => "mediaList")

      expect(response.parsed_body["scrollProps"]["mediaList"]).to include("reset" => true)
      expect(response.parsed_body["mergeProps"]).not_to include("mediaList")
    end
  end
end

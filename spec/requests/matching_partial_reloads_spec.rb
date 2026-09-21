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
  end

  describe "the names the props were declared with" do
    it "still returns props asked for in snake_case" do
      expect(props_for("X-Inertia-Partial-Data" => "media_list")).to contain_exactly("mediaList")
    end

    it "still omits props excepted in snake_case" do
      expect(props_for("X-Inertia-Partial-Except" => "media_list")).to contain_exactly("currentUser", "posts")
    end
  end

  describe "resetting a merge prop" do
    it "reports the reset under the camelCase name" do
      get "/camelized_props/merged",
          headers: partial_headers.merge("X-Inertia-Reset" => "mediaList")

      expect(response.parsed_body["scrollProps"]["mediaList"]).to include("reset" => true)
      expect(response.parsed_body["mergeProps"]).not_to include("mediaList")
    end

    it "accepts the reset under the name the prop was declared with" do
      get "/camelized_props/merged",
          headers: partial_headers.merge("X-Inertia-Reset" => "media_list")

      expect(response.parsed_body["scrollProps"]["mediaList"]).to include("reset" => true)
    end
  end

  describe "skipping a once prop the client already has" do
    it "omits it when named in camelCase" do
      get "/camelized_props/deferred",
          headers: partial_headers.merge("X-Inertia-Except-Once-Props" => "rememberedProps")

      expect(response.parsed_body["props"]).not_to have_key("rememberedProps")
    end

    it "omits it when named as it was declared" do
      get "/camelized_props/deferred",
          headers: partial_headers.merge("X-Inertia-Except-Once-Props" => "remembered_props")

      expect(response.parsed_body["props"]).not_to have_key("rememberedProps")
    end
  end
end

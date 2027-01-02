# frozen_string_literal: true

RSpec.describe "camelizing the page metadata", type: :request do
  let(:headers) { { "X-Inertia" => "true" } }

  describe "merge metadata" do
    before { get "/camelized_props/merged", headers: headers }

    it "names the same props the response does" do
      expect(response.parsed_body["props"].keys).to include(*response.parsed_body["mergeProps"])
    end

    it "camelizes every list of prop paths" do
      expect(response.parsed_body).to include(
        "mergeProps" => %w[mediaList chatMessages blogPosts],
        "prependProps" => %w[newArrivals],
        "deepMergeProps" => %w[userSettings],
        "matchPropsOn" => %w[blogPosts.postId]
      )
    end

    it "camelizes the scroll prop names without touching their pagination" do
      expect(response.parsed_body["scrollProps"]).to eq(
        "mediaList" => {
          "pageName" => "cursor", "previousPage" => nil, "nextPage" => 2, "currentPage" => 1, "reset" => false
        }
      )
    end
  end

  describe "deferred and once metadata" do
    before { get "/camelized_props/deferred", headers: headers }

    it "camelizes the deferred prop names but not the group they are under" do
      expect(response.parsed_body["deferredProps"]).to eq("sidebar_group" => %w[userStats])
    end

    it "camelizes a once key derived from the prop name" do
      expect(response.parsed_body["onceProps"]).to include(
        "rememberedProps" => { "prop" => "rememberedProps" }
      )
    end

    it "leaves a once key the application chose alone" do
      expect(response.parsed_body["onceProps"]).to include(
        "a_key_of_its_own" => { "prop" => "keyedProps" }
      )
    end
  end

  describe "live prop names" do
    it "camelizes the names of the props a page subscribes to" do
      get "/camelized_props/live", headers: headers

      expect(response.parsed_body["liveProps"].keys).to eq(%w[userStats])
    end
  end

  describe "rescued prop names" do
    it "camelizes the name of a prop that failed to resolve" do
      get "/camelized_props/rescued", headers: headers.merge(
        "X-Inertia-Partial-Component" => "TestComponent", "X-Inertia-Partial-Data" => "revenueReport"
      )

      expect(response.parsed_body).to include("rescuedProps" => %w[revenueReport])
      expect(response.parsed_body["props"]).not_to have_key("revenueReport")
    end
  end

  describe "shared prop names" do
    it "camelizes the names the page reports as shared" do
      get "/shared_props", headers: headers

      expect(response.parsed_body).to include(
        "sharedProps" => %w[currentAccount],
        "props" => { "currentAccount" => { "accountName" => "hatena" }, "mediaList" => [] }
      )
    end
  end

  describe "flash keys" do
    it "camelizes the names the client reads the flash by" do
      get "/camelized_props/flashed", headers: headers

      expect(response.parsed_body["flash"]).to eq("paymentCompleted" => "done")
    end
  end
end

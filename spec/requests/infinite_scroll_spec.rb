# frozen_string_literal: true

# The failure this gem exists to prevent. A scroll prop whose name is more than
# one word is renamed in `props` but not in the metadata that tells the client
# what to merge, so the client looks the prop up, finds nothing, and replaces
# the list it had accumulated instead of appending to it. Props of a single
# word hide the problem, because camelizing them changes nothing.
RSpec.describe "an infinite scroll", type: :request do
  def fetch_page(number, intent: nil)
    headers = { "X-Inertia" => "true", "X-Inertia-Partial-Component" => "TestComponent" }
    headers["X-Inertia-Infinite-Scroll-Merge-Intent"] = intent if intent

    get "/camelized_props/scrolling", params: { page: number }, headers: headers
    response.parsed_body
  end

  # What the client does with a page it receives: read the prop name out of the
  # metadata, look the prop up by it, and append. `fetch` is the point of it,
  # since a name that names nothing raises here rather than quietly leaving the
  # accumulated list to be replaced.
  def merge(accumulated, page)
    name = page.fetch("scrollProps").keys.sole
    arriving = page.fetch("props").fetch(name)

    page.fetch("mergeProps", []).include?(name) ? accumulated + arriving : arriving
  end

  it "accumulates the pages it is given" do
    accumulated = merge([], fetch_page(1))
    accumulated = merge(accumulated, fetch_page(2, intent: "append"))

    expect(accumulated).to eq(
      [
        { "mediaId" => 1, "createdAt" => "2026-09-20" },
        { "mediaId" => 2, "createdAt" => "2026-09-21" }
      ]
    )
  end

  it "reports where the next page is under the camelized name" do
    expect(fetch_page(1).fetch("scrollProps")).to eq(
      "mediaList" => {
        "pageName" => "page", "previousPage" => nil, "nextPage" => 2, "currentPage" => 1, "reset" => false
      }
    )
  end

  it "names fields that exist in the props it matches on" do
    get "/camelized_props/merged", headers: { "X-Inertia" => "true", "X-Inertia-Partial-Component" => "TestComponent" }
    prop, field = response.parsed_body["matchPropsOn"].first.split(".")

    expect(response.parsed_body["props"].fetch(prop).first).to have_key(field)
  end
end

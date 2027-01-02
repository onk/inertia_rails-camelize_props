# frozen_string_literal: true

class CamelizedPropsController < ApplicationController
  inertia_config(camelize_props: true)

  def plain
    render inertia: "TestComponent", props: {
      media_list: [{ media_id: 1, created_at: "2026-09-21" }],
      current_user: { first_name: "onk" },
      posts: []
    }
  end

  def nested
    render inertia: "TestComponent", props: {
      user_profile: -> { { first_name: "onk", recent_posts: -> { raise "recent_posts was evaluated" } } }
    }
  end

  def meta_tagged
    inertia_meta.add(name: "description", content: "the media you are watching")

    render inertia: "TestComponent", props: { media_list: [] }
  end

  def create
    permitted = params.require(:media_item).permit(:media_id, :created_at)

    render inertia: "TestComponent", props: { media_list: [permitted.to_h] }
  end

  def echoed
    render json: { keys: params.to_unsafe_h.keys }
  end

  def enumerated
    render inertia: "TestComponent", props: {
      media_list: params.require(:media_item).to_unsafe_h.keys
    }
  end

  def expected
    permitted = params.expect(media_item: [:media_id, { nested_things: [[:thing_name]] }])

    render inertia: "TestComponent", props: {
      media_list: [permitted.to_h],
      first_thing_name: params.dig(:media_item, :nested_things, 0, :thing_name)
    }
  end

  def flashed
    flash.now.inertia[:payment_completed] = "done"

    render inertia: "TestComponent", props: { media_list: [] }
  end

  def merged
    render inertia: "TestComponent", props: {
      media_list: InertiaRails.scroll(SCROLL_METADATA) { [{ media_id: 1 }] },
      chat_messages: InertiaRails.merge { [] },
      new_arrivals: InertiaRails.merge(prepend: true) { [] },
      user_settings: InertiaRails.deep_merge { {} },
      blog_posts: InertiaRails.merge(match_on: :post_id) { [{ post_id: 1 }] }
    }
  end

  def deferred
    render inertia: "TestComponent", props: {
      user_stats: InertiaRails.defer(group: "sidebar_group") { {} },
      remembered_props: InertiaRails.once { {} },
      keyed_props: InertiaRails.once(key: "a_key_of_its_own") { {} }
    }
  end

  def live
    render inertia: "TestComponent", props: { user_stats: InertiaRails.live("stats") { {} } }
  end

  def rescued
    render inertia: "TestComponent", props: {
      revenue_report: InertiaRails.defer(rescue: true) { raise "the report could not be built" }
    }
  end

  # Two pages of records, so that a second request returns something the first
  # one did not.
  MEDIA_PAGES = [
    [{ media_id: 1, created_at: "2026-09-20" }],
    [{ media_id: 2, created_at: "2026-09-21" }]
  ].freeze

  def scrolling
    page = params.fetch(:page, 1).to_i

    render inertia: "TestComponent", props: {
      media_list: InertiaRails.scroll(
        page_name: "page",
        previous_page: (page - 1 if page > 1),
        next_page: (page + 1 if page < MEDIA_PAGES.size),
        current_page: page
      ) { MEDIA_PAGES.fetch(page - 1, []) }
    }
  end

  SCROLL_METADATA = {
    page_name: "cursor",
    previous_page: nil,
    next_page: 2,
    current_page: 1
  }.freeze
end

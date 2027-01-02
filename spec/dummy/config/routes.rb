# frozen_string_literal: true

Rails.application.routes.draw do
  post "props/create" => "props#create"
  get "props/plain" => "props#plain"
  get "camelized_props/plain" => "camelized_props#plain"
  get "camelized_props/nested" => "camelized_props#nested"
  get "camelized_props/meta_tagged" => "camelized_props#meta_tagged"
  post "camelized_props/create" => "camelized_props#create"
  post "camelized_props/echoed" => "camelized_props#echoed"
  post "camelized_props/enumerated" => "camelized_props#enumerated"
  post "camelized_props/expected" => "camelized_props#expected"
  get "camelized_props/flashed" => "camelized_props#flashed"
  get "camelized_props/merged" => "camelized_props#merged"
  get "camelized_props/deferred" => "camelized_props#deferred"
  get "camelized_props/live" => "camelized_props#live"
  get "camelized_props/rescued" => "camelized_props#rescued"
  get "camelized_props/scrolling" => "camelized_props#scrolling"
  get "shared_props" => "shared_props#index"
  post "media_items" => "media_items#create"
  get "recorded_props" => "recorded_props#show"
end

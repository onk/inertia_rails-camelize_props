# frozen_string_literal: true

Rails.application.routes.draw do
  get "props/plain" => "props#plain"
  get "camelized_props/plain" => "camelized_props#plain"
  get "camelized_props/meta_tagged" => "camelized_props#meta_tagged"
  get "camelized_props/flashed" => "camelized_props#flashed"
  get "camelized_props/merged" => "camelized_props#merged"
  get "camelized_props/deferred" => "camelized_props#deferred"
  get "camelized_props/rescued" => "camelized_props#rescued"
  get "shared_props" => "shared_props#index"
end

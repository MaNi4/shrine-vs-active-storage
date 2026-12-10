require "shrine"
require "shrine/storage/file_system"

Shrine.storages = {
  cache:         Shrine::Storage::FileSystem.new(Rails.root.join("tmp/storage/shrine"), prefix: "cache"),
  store:         Shrine::Storage::FileSystem.new(Rails.root.join("tmp/storage/shrine"), prefix: "store"),
  private_store: Shrine::Storage::FileSystem.new(Rails.root.join("tmp/storage/shrine_private"), prefix: "store")
}

Shrine.plugin :activerecord
Shrine.plugin :cached_attachment_data
Shrine.plugin :restore_cached_data
Shrine.plugin :determine_mime_type, analyzer: :marcel
Shrine.plugin :store_dimensions, analyzer: :ruby_vips, on_error: :ignore # PDFs have no dimensions
Shrine.plugin :validation_helpers

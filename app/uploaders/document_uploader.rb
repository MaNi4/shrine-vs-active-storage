class DocumentUploader < Shrine
  plugin :default_storage, store: :private_store

  Attacher.validate do
    validate_max_size 1.megabyte
    validate_mime_type %w[image/png application/pdf]
    validate_max_dimensions [2000, 2000] if file.mime_type == "image/png"
  end
end

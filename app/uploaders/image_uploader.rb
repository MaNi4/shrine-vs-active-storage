class ImageUploader < Shrine
  plugin :derivatives

  Attacher.derivatives :crop do |original, left:, top:, width:, height:|
    cropped = ImageProcessing::Vips.source(original).crop(left, top, width, height)

    { large: cropped.call, thumbnail: cropped.resize_to_limit!(150, 150) }
  end
end

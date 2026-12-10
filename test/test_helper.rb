ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module UploadHelpers
  # A PDF that pretends to be a PNG: wrong extension and wrong content type.
  def disguised_pdf_upload
    Rack::Test::UploadedFile.new(file_fixture("document.pdf"), "image/png", original_filename: "photo.png")
  end

  def dimensions_of(file)
    image = Vips::Image.new_from_file(file.path)
    [image.width, image.height]
  end
end

class ActiveSupport::TestCase
  include ActionDispatch::TestProcess::FixtureFile
  include UploadHelpers
end

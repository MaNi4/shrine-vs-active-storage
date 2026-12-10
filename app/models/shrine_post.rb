class ShrinePost < ApplicationRecord
  include DocumentUploader::Attachment(:document)
  include ImageUploader::Attachment(:cover)

  validates :title, presence: true
end

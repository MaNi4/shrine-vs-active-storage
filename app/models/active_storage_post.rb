class ActiveStoragePost < ApplicationRecord
  has_one_attached :document, service: :private
  has_one_attached :cover

  validates :title, presence: true
  validates :document, content_type: %w[image/png application/pdf], size: { less_than: 1.megabyte }
  validates :document, dimension: { width: { max: 2000 }, height: { max: 2000 } }, if: -> { document.image? }
end

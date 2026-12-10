require "test_helper"

class ActiveStoragePostTest < ActiveSupport::TestCase
  test "active_storage_validations rejects a disallowed document before uploading it" do
    assert_rejected_before_upload fixture_file_upload("program.exe")
  end

  test "active_storage_validations rejects a too large image before uploading it" do
    assert_rejected_before_upload fixture_file_upload("large.png")
  end

  test "identifies the content type from the file content" do
    post = ActiveStoragePost.new(title: "Post", document: disguised_pdf_upload)

    assert_equal "application/pdf", post.document.content_type
  end

  test "does not know image dimensions during validation" do
    post = ActiveStoragePost.new(title: "Post", document: fixture_file_upload("photo.png"))

    post.validate

    assert_not post.document.metadata.key?(:width)
  end

  test "leaves no file in storage when the transaction rolls back" do
    post = nil

    ActiveRecord::Base.transaction(requires_new: true) do
      post = ActiveStoragePost.create!(title: "Post", document: fixture_file_upload("document.pdf"))
      raise ActiveRecord::Rollback
    end

    assert_not post.document.blob.service.exist?(post.document.key)
  end

  test "stores documents and covers on different services" do
    post = ActiveStoragePost.create!(title: "Post", document: fixture_file_upload("document.pdf"), cover: fixture_file_upload("photo.png"))

    assert_equal "private", post.document.blob.service_name
    assert_equal "test", post.cover.blob.service_name
  end

  test "crops the cover to the given coordinates when the variant is requested" do
    post = ActiveStoragePost.create!(title: "Post", cover: fixture_file_upload("photo.png"))

    variant = post.cover.variant(crop: [10, 20, 600, 400]).processed

    assert_equal [600, 400], variant.image.blob.open { |file| dimensions_of(file) }
  end

  test "keeps an abandoned direct upload as an unattached blob" do
    blob = ActiveStorage::Blob.create_and_upload!(io: file_fixture("document.pdf").open, filename: "document.pdf")

    assert_includes ActiveStorage::Blob.unattached, blob
  end

  test "queries every record's attachment separately unless it is preloaded" do
    3.times { ActiveStoragePost.create!(title: "Post", document: fixture_file_upload("document.pdf")) }

    ActiveRecord::Base.uncached do
      # posts, then an attachment and a blob for each post
      assert_queries_count(1 + 3 * 2) { ActiveStoragePost.all.each { it.document.filename } }
      # the same five queries for any number of posts
      assert_queries_count(5) { ActiveStoragePost.with_attached_document.each { it.document.filename } }
    end
  end

  private

  def assert_rejected_before_upload(upload)
    post = ActiveStoragePost.new(title: "Post", document: upload)

    assert_no_difference -> { ActiveStorage::Blob.count } do
      assert_not post.save
    end
    assert_predicate post.errors[:document], :any?
  end
end

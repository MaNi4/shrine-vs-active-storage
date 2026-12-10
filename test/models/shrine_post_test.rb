require "test_helper"

class ShrinePostTest < ActiveSupport::TestCase
  test "validates the document as soon as it is assigned" do
    post = ShrinePost.new(document: fixture_file_upload("program.exe"))

    assert_not_empty post.document_attacher.errors
  end

  test "identifies the content type from the file content" do
    post = ShrinePost.new(title: "Post", document: disguised_pdf_upload)

    assert_equal "application/pdf", post.document.mime_type
  end

  test "knows image dimensions during validation" do
    post = ShrinePost.new(title: "Post", document: fixture_file_upload("large.png"))

    assert_not post.valid?
    assert_equal [3000, 3000], post.document.dimensions
  end

  test "keeps the file in temporary storage when the transaction rolls back" do
    post = nil

    ActiveRecord::Base.transaction(requires_new: true) do
      post = ShrinePost.create!(title: "Post", document: fixture_file_upload("document.pdf"))
      raise ActiveRecord::Rollback
    end

    assert_equal :cache, post.document.storage_key
  end

  test "moves documents and covers to their own permanent storage after commit" do
    post = ShrinePost.create!(title: "Post", document: fixture_file_upload("document.pdf"), cover: fixture_file_upload("photo.png"))

    assert_equal :private_store, post.document.storage_key
    assert_equal :store, post.cover.storage_key
  end

  test "stores location and metadata in a single column" do
    post = ShrinePost.create!(title: "Post", document: fixture_file_upload("document.pdf"))

    assert_equal %w[id metadata storage], JSON.parse(post.reload.document_data).keys.sort
  end

  test "loads attachments together with the records" do
    3.times { ShrinePost.create!(title: "Post", document: fixture_file_upload("document.pdf")) }

    ActiveRecord::Base.uncached do
      assert_queries_count(1) { ShrinePost.all.each { it.document.original_filename } }
    end
  end

  test "crops the cover to the given coordinates and stores the result" do
    post = ShrinePost.create!(title: "Post", cover: fixture_file_upload("photo.png"))

    post.cover_derivatives!(:crop, left: 10, top: 20, width: 600, height: 400)

    assert_equal [600, 400], post.cover(:large).download { |file| dimensions_of(file) }
    assert_equal [150, 100], post.cover(:thumbnail).download { |file| dimensions_of(file) }
  end
end

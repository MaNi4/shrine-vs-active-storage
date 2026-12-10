require "test_helper"

# A user picks a document, leaves the title empty and submits. The form comes
# back with an error, the user fills in the title and submits again.
class FormResubmissionTest < ActionDispatch::IntegrationTest
  test "Active Storage loses the document" do
    post active_storage_posts_path, params: { active_storage_post: { title: "", document: fixture_file_upload("document.pdf") } }

    assert_response :unprocessable_content
    assert_select "input[type=hidden][name='active_storage_post[document]']", count: 0
  end

  test "Active Storage keeps the document when it was uploaded directly" do
    blob = ActiveStorage::Blob.create_and_upload!(io: file_fixture("document.pdf").open, filename: "document.pdf", service_name: :private)

    post active_storage_posts_path, params: { active_storage_post: { title: "", document: blob.signed_id } }
    assert_response :unprocessable_content

    post active_storage_posts_path, params: { active_storage_post: { title: "Post", document: blob.signed_id } }
    assert_equal blob, ActiveStoragePost.last.document.blob
  end

  test "Shrine keeps the document in a hidden field" do
    post shrine_posts_path, params: { shrine_post: { title: "", document: fixture_file_upload("document.pdf") } }
    assert_response :unprocessable_content

    cached_document = css_select("input[type=hidden][name='shrine_post[document]']").sole["value"]
    post shrine_posts_path, params: { shrine_post: { title: "Post", document: cached_document } }

    assert_equal "document.pdf", ShrinePost.last.document.original_filename
  end
end

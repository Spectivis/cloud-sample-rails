require "test_helper"

class EntriesTest < ActionDispatch::IntegrationTest
  test "the guestbook page lists entries" do
    Entry.create!(name: "Ada", message: "Hello")

    get root_path

    assert_response :success
    assert_select "h1", "Your starter Rails app"
    assert_includes response.body, "Hello"
    assert_includes response.body, "Waiting for the queue worker"
  end

  test "posting adds an entry and enqueues the job" do
    assert_enqueued_with(job: ProcessEntryJob) do
      post entries_path, params: { name: "Ada", message: "Hello" }
    end

    assert_redirected_to root_path(anchor: "guestbook")
  end

  test "an entry without a message is refused" do
    assert_no_difference("Entry.count") do
      post entries_path, params: { name: "Ada", message: "" }
    end

    assert_response :unprocessable_entity
  end

  test "the job marks the entry processed" do
    entry = Entry.create!(name: "Ada", message: "Hello")

    perform_enqueued_jobs do
      ProcessEntryJob.perform_later(entry.id)
    end

    assert_not_nil entry.reload.processed_at
  end

  test "a photo is saved with the entry and shown" do
    post entries_path, params: { name: "Ada", message: "Hello", photo: fixture_file_upload("pixel.png", "image/png") }

    assert Entry.last.photo.attached?
    get root_path
    assert_select "img[alt='Photo from Ada']"
  end

  test "a file that is not an image is refused" do
    assert_no_difference("Entry.count") do
      post entries_path, params: { name: "Ada", message: "Hello", photo: fixture_file_upload("note.txt", "text/plain") }
    end

    assert_response :unprocessable_entity
    assert_includes response.body, "must be an image"
  end
end

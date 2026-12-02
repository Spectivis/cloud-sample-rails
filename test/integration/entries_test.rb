require "test_helper"

class EntriesTest < ActionDispatch::IntegrationTest
  test "the guestbook page lists entries" do
    Entry.create!(name: "Ada", message: "Hello")

    get root_path

    assert_response :success
    assert_select "h1", "Guestbook"
    assert_includes response.body, "Hello"
  end

  test "posting adds an entry and enqueues the job" do
    assert_enqueued_with(job: ProcessEntryJob) do
      post entries_path, params: { name: "Ada", message: "Hello" }
    end

    assert_redirected_to root_path
  end

  test "the job marks the entry processed" do
    entry = Entry.create!(name: "Ada", message: "Hello")

    perform_enqueued_jobs do
      ProcessEntryJob.perform_later(entry.id)
    end

    assert_not_nil entry.reload.processed_at
  end

  test "the health check answers" do
    get rails_health_check_path

    assert_response :success
  end
end

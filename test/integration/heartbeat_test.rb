require "test_helper"

class HeartbeatTest < ActionDispatch::IntegrationTest
  test "the page waits for the first heartbeat" do
    get root_path

    assert_includes response.body, "the first heartbeat arrives within a minute"
  end

  test "the job records the time and the page shows it" do
    HeartbeatJob.perform_now
    HeartbeatJob.perform_now

    assert_equal 1, Heartbeat.count
    get root_path
    assert_includes response.body, "last heartbeat"
  end
end

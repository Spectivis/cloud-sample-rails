class HeartbeatJob < ApplicationJob
  def perform
    Heartbeat.beat!
  end
end

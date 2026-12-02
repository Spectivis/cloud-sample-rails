# One row that the scheduled job keeps current, so the page can show the last beat.
class Heartbeat < ApplicationRecord
  def self.beat!
    (first || new).update!(beat_at: Time.current)
  end

  def self.last_beat_at
    first&.beat_at
  end
end

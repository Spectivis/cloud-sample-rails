class ProcessEntryJob < ApplicationJob
  def perform(entry_id)
    Entry.find(entry_id).update!(processed_at: Time.current)
  end
end

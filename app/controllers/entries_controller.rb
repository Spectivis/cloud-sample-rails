class EntriesController < ApplicationController
  def index
    @entry = Entry.new
    load_page
  end

  def create
    @entry = Entry.new(entry_params)

    if @entry.save
      ProcessEntryJob.perform_later(@entry.id)
      redirect_to root_path(anchor: "guestbook")
    else
      load_page
      render :index, status: :unprocessable_entity
    end
  end

  private

  def load_page
    @entries = Entry.with_attached_photo.order(id: :desc).limit(20)
    @heartbeat = Heartbeat.last_beat_at
  end

  def entry_params
    params.permit(:name, :message, :photo)
  end
end

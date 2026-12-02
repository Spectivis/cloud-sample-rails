class EntriesController < ApplicationController
  def index
    @entries = Entry.order(id: :desc).limit(20)
  end

  def create
    @entry = Entry.new(entry_params)

    if @entry.save
      ProcessEntryJob.perform_later(@entry.id)
      redirect_to root_path
    else
      @entries = Entry.order(id: :desc).limit(20)
      render :index, status: :unprocessable_entity
    end
  end

  private

  def entry_params
    params.permit(:name, :message)
  end
end

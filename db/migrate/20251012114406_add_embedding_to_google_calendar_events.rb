class AddEmbeddingToGoogleCalendarEvents < ActiveRecord::Migration[8.0]
  def change
    add_column :google_calendar_events, :embedding, :vector, limit: 1024
    add_index :google_calendar_events, :embedding, using: :ivfflat
  end
end

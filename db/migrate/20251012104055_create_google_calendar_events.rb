class CreateGoogleCalendarEvents < ActiveRecord::Migration[8.0]
  def change
    create_table :google_calendar_events do |t|
      t.references :user, null: false, foreign_key: true
      t.string :google_event_id
      t.string :title
      t.text :description
      t.datetime :start_time
      t.datetime :end_time
      t.text :attendees

      t.timestamps
    end
  end
end

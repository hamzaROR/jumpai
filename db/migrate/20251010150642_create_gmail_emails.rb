class CreateGmailEmails < ActiveRecord::Migration[8.0]
  def change
    create_table :gmail_emails do |t|
      t.references :user, null: false, foreign_key: true
      t.string :gmail_message_id
      t.string :thread_id
      t.string :sender
      t.string :subject
      t.text :snippet
      t.text :body
      t.datetime :received_at

      t.timestamps
    end
  end
end

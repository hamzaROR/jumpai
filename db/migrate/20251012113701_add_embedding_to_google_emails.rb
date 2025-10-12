class AddEmbeddingToGoogleEmails < ActiveRecord::Migration[8.0]
  def change
    add_column :gmail_emails, :embedding, :vector, limit: 1024
    add_index :gmail_emails, :embedding, using: :ivfflat
  end
end

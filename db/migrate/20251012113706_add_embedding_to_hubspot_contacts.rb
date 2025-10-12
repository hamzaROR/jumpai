class AddEmbeddingToHubspotContacts < ActiveRecord::Migration[8.0]
  def change
    add_column :hubspot_contacts, :embedding, :vector, limit: 1024
    add_index :hubspot_contacts, :embedding, using: :ivfflat
  end
end
